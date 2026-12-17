import { getSql, json, readJsonBody, isValidEmail } from "../../lib/db.js";
import { verifyPassword, createSessionToken, setSessionCookie, sanitizeUser } from "../../lib/auth.js";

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

  const email = String(body.email || "").trim().toLowerCase();
  const password = String(body.password || "");

  if (!email || !password) {
    return json(res, 400, { error: "Ju lutemi plotësoni email-in dhe fjalëkalimin." });
  }
  if (!isValidEmail(email)) {
    return json(res, 400, { error: "Email-i nuk është i vlefshëm." });
  }

  try {
    const rows = await sql`
      SELECT id, full_name, email, password_hash, created_at
      FROM users
      WHERE email = ${email}
      LIMIT 1
    `;

    const user = rows[0];
    if (!user || !user.password_hash || !verifyPassword(password, user.password_hash)) {
      return json(res, 401, { error: "Email ose fjalëkalim i pasaktë." });
    }

    const token = createSessionToken({ uid: user.id, email: user.email });
    setSessionCookie(res, token);

    return json(res, 200, { ok: true, user: sanitizeUser(user) });
  } catch (error) {
    console.error("Login error:", error);
    return json(res, 500, { error: "Ndodhi një gabim gjatë hyrjes." });
  }
}
