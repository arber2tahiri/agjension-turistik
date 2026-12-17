import { getSql, json } from "../../lib/db.js";
import { getSessionFromRequest, sanitizeUser } from "../../lib/auth.js";

export default async function handler(req, res) {
  if (req.method !== "GET") {
    res.setHeader("Allow", "GET");
    return json(res, 405, { error: "Metoda nuk lejohet." });
  }

  const session = getSessionFromRequest(req);
  if (!session || !session.uid) {
    return json(res, 200, { authenticated: false, user: null });
  }

  const sql = getSql();
  if (!sql) {
    return json(res, 500, { error: "Lidhja me databazën nuk është konfiguruar (DATABASE_URL)." });
  }

  try {
    const rows = await sql`
      SELECT id, full_name, email, created_at
      FROM users
      WHERE id = ${session.uid}
      LIMIT 1
    `;
    if (!rows.length) {
      return json(res, 200, { authenticated: false, user: null });
    }
    return json(res, 200, { authenticated: true, user: sanitizeUser(rows[0]) });
  } catch (error) {
    console.error("Auth me error:", error);
    return json(res, 500, { error: "Ndodhi një gabim gjatë verifikimit të sesionit." });
  }
}
