import { getSql, json, readJsonBody, isValidEmail } from "../../lib/db.js";
import { hashPassword, createSessionToken, setSessionCookie, sanitizeUser } from "../../lib/auth.js";

export default async function handler(req, res) {
  if (req.method !== "POST") {
    res.setHeader("Allow", "POST");
    return json(res, 405, { error: "Metoda nuk lejohet." });
  }

  const sql = getSql();
  if (!sql) {
    return json(res, 500, { error: "Lidhja me databazën nuk është konfiguruar (DATABASE_URL)." });
  }
  if (!process.env.AUTH_SECRET && !process.env.JWT_SECRET) {
    return json(res, 500, { error: "AUTH_SECRET nuk është konfiguruar në server." });
  }

  const parsed = readJsonBody(req);
  if (parsed.error) return json(res, 400, { error: parsed.error });
  const { body } = parsed;

  const fullName = String(body.full_name || "").trim();
  const email = String(body.email || "").trim().toLowerCase();
  const password = String(body.password || "");

  if (!fullName || !email || !password) {
    return json(res, 400, { error: "Ju lutemi plotësoni emrin, email-in dhe fjalëkalimin." });
  }
  if (fullName.length < 2 || fullName.length > 120) {
    return json(res, 400, { error: "Emri duhet të ketë 2-120 karaktere." });
  }
  if (!isValidEmail(email) || email.length > 200) {
    return json(res, 400, { error: "Email-i nuk është i vlefshëm." });
  }
  if (password.length < 8) {
    return json(res, 400, { error: "Fjalëkalimi duhet të ketë të paktën 8 karaktere." });
  }
  if (password.length > 200) {
    return json(res, 400, { error: "Fjalëkalimi është shumë i gjatë." });
  }

  try {
    const existing = await sql`SELECT id FROM users WHERE email = ${email} LIMIT 1`;
    if (existing.length) {
      return json(res, 409, { error: "Ky email është i regjistruar tashmë." });
    }

    const passwordHash = hashPassword(password);
    const rows = await sql`
      INSERT INTO users (full_name, email, password_hash)
      VALUES (${fullName}, ${email}, ${passwordHash})
      RETURNING id, full_name, email, created_at
    `;

    const user = rows[0];
    const token = createSessionToken({ uid: user.id, email: user.email });
    setSessionCookie(res, token);

    return json(res, 201, { ok: true, user: sanitizeUser(user) });
  } catch (error) {
    console.error("Register error:", error);
    return json(res, 500, { error: "Ndodhi një gabim gjatë regjistrimit." });
  }
}
