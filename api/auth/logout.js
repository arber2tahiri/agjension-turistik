import { json } from "../../lib/db.js";
import { clearSessionCookie } from "../../lib/auth.js";

export default async function handler(req, res) {
  if (req.method !== "POST") {
    res.setHeader("Allow", "POST");
    return json(res, 405, { error: "Metoda nuk lejohet." });
  }

  clearSessionCookie(res);
  return json(res, 200, { ok: true });
}
