import { getSql, json, readJsonBody, isValidEmail } from "../../lib/db.js";
import { getSessionFromRequest, sanitizeUser, verifyPassword, hashPassword } from "../../lib/auth.js";

export default async function handler(req, res) {
  if (req.method !== "PUT") {
    res.setHeader("Allow", "PUT");
    return json(res, 405, { error: "Metoda nuk lejohet." });
  }

  const session = getSessionFromRequest(req);
  if (!session || !session.uid) {
    return json(res, 401, { error: "Duhet të jeni i kyçur." });
  }

  const sql = getSql();
  if (!sql) {
    return json(res, 500, { error: "Lidhja me databazën nuk është konfiguruar (DATABASE_URL)." });
  }

  const parsed = readJsonBody(req);
  if (parsed.error) return json(res, 400, { error: parsed.error });
  const { body } = parsed;

  const fullName = String(body.full_name || "").trim();
  const email = String(body.email || "").trim().toLowerCase();
  const newPassword = String(body.new_password || "");
  const currentPassword = String(body.current_password || "");

  if (!fullName || !email) {
    return json(res, 400, { error: "Emri dhe email-i janë të detyrueshëm." });
  }
  if (fullName.length < 2 || fullName.length > 120) {
    return json(res, 400, { error: "Emri duhet të ketë 2-120 karaktere." });
  }
  if (!isValidEmail(email) || email.length > 200) {
    return json(res, 400, { error: "Email-i nuk është i vlefshëm." });
  }
  if (newPassword && newPassword.length < 8) {
    return json(res, 400, { error: "Fjalëkalimi i ri duhet të ketë të paktën 8 karaktere." });
  }
  if (newPassword && newPassword.length > 200) {
    return json(res, 400, { error: "Fjalëkalimi i ri është shumë i gjatë." });
  }

  try {
    const currentRows = await sql`
      SELECT id, full_name, email, password_hash, created_at
      FROM users
      WHERE id = ${session.uid}
      LIMIT 1
    `;
    const current = currentRows[0];
    if (!current) {
      return json(res, 401, { error: "Sesioni nuk është i vlefshëm. Kyçuni përsëri." });
    }

    const emailChanged = email !== String(current.email).toLowerCase();
    if ((emailChanged || newPassword) && !currentPassword) {
      return json(res, 400, { error: "Për të ndryshuar email-in ose fjalëkalimin, shkruani fjalëkalimin aktual." });
    }
    if ((emailChanged || newPassword) && !verifyPassword(currentPassword, current.password_hash)) {
      return json(res, 401, { error: "Fjalëkalimi aktual nuk është i saktë." });
    }

    if (emailChanged) {
      const existing = await sql`SELECT id FROM users WHERE email = ${email} AND id <> ${session.uid} LIMIT 1`;
      if (existing.length) {
        return json(res, 409, { error: "Ky email është përdorur nga një llogari tjetër." });
      }
    }

    const passwordHash = newPassword ? hashPassword(newPassword) : current.password_hash;
    const rows = await sql`
      UPDATE users
      SET full_name = ${fullName}, email = ${email}, password_hash = ${passwordHash}
      WHERE id = ${session.uid}
      RETURNING id, full_name, email, created_at
    `;

    return json(res, 200, { ok: true, user: sanitizeUser(rows[0]) });
  } catch (error) {
    console.error("Profile update error:", error);
    return json(res, 500, { error: "Ndodhi një gabim gjatë përditësimit të profilit." });
  }
}
