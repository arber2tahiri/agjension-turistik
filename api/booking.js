import { neon } from "@neondatabase/serverless";

function json(res, status, body) {
  const payload = JSON.stringify(body);
  res.statusCode = status;
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("Content-Length", Buffer.byteLength(payload));
  res.end(payload);
}

function getConnectionString() {
  return (
    process.env.DATABASE_URL ||
    process.env.POSTGRES_URL ||
    process.env.POSTGRES_PRISMA_URL ||
    process.env.NEON_DATABASE_URL ||
    ""
  );
}

function parseGuests(value) {
  if (value === "5+") return 5;
  const n = Number.parseInt(String(value), 10);
  return Number.isFinite(n) && n > 0 ? n : NaN;
}

function isValidEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

function isValidDate(value) {
  return /^\d{4}-\d{2}-\d{2}$/.test(value) && !Number.isNaN(new Date(value).getTime());
}

export default async function handler(req, res) {
  if (req.method !== "POST") {
    res.setHeader("Allow", "POST");
    return json(res, 405, { error: "Metoda nuk lejohet." });
  }

  const connectionString = getConnectionString();
  if (!connectionString) {
    return json(res, 500, {
      error: "Lidhja me databazën nuk është konfiguruar. Kontrollo DATABASE_URL në Vercel.",
    });
  }

  let body = req.body;
  if (typeof body === "string") {
    try {
      body = JSON.parse(body);
    } catch {
      return json(res, 400, { error: "Të dhënat e dërguara nuk janë të vlefshme." });
    }
  }
  if (!body || typeof body !== "object") {
    return json(res, 400, { error: "Të dhënat e dërguara nuk janë të vlefshme." });
  }

  const hotel = String(body.hotel || "").trim();
  const city = String(body.city || "").trim();
  const name = String(body.name || "").trim();
  const email = String(body.email || "").trim().toLowerCase();
  const arrival = String(body.arrival || "").trim();
  const departure = String(body.departure || "").trim();
  const guests = parseGuests(body.guests);

  if (!hotel || !city || !name || !email || !arrival || !departure) {
    return json(res, 400, { error: "Ju lutemi plotësoni të gjitha fushat." });
  }
  if (!isValidEmail(email)) {
    return json(res, 400, { error: "Email-i nuk është i vlefshëm." });
  }
  if (!isValidDate(arrival) || !isValidDate(departure)) {
    return json(res, 400, { error: "Datat nuk janë të vlefshme." });
  }
  if (new Date(departure) <= new Date(arrival)) {
    return json(res, 400, { error: "Data e daljes duhet të jetë pas datës së hyrjes." });
  }
  if (!Number.isFinite(guests) || guests < 1 || guests > 20) {
    return json(res, 400, { error: "Numri i mysafirëve nuk është i vlefshëm." });
  }
  if (name.length > 120 || email.length > 200 || hotel.length > 200 || city.length > 120) {
    return json(res, 400, { error: "Të dhënat janë shumë të gjata." });
  }

  try {
    const sql = neon(connectionString);

    const rows = await sql`
      SELECT h.id
      FROM hotels h
      JOIN destinations d ON d.id = h.destination_id
      WHERE h.name = ${hotel} AND d.city = ${city}
      LIMIT 1
    `;

    if (!rows.length) {
      return json(res, 400, { error: "Hoteli i zgjedhur nuk u gjet. Ju lutemi provoni përsëri." });
    }

    const hotelId = rows[0].id;

    await sql`
      INSERT INTO booking_requests (hotel_id, full_name, email, arrival_date, departure_date, guests, status)
      VALUES (${hotelId}, ${name}, ${email}, ${arrival}, ${departure}, ${guests}, 'pending')
    `;

    return json(res, 200, { ok: true, message: "Kërkesa u ruajt me sukses." });
  } catch (error) {
    console.error("Booking API error:", error);
    return json(res, 500, {
      error: "Ndodhi një gabim gjatë dërgimit të kërkesës. Ju lutemi provoni përsëri.",
    });
  }
}
