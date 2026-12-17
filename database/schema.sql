
PRAGMA foreign_keys = ON;

CREATE TABLE continents (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name_en TEXT NOT NULL UNIQUE,
  name_sq TEXT NOT NULL
);

CREATE TABLE countries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  continent_id INTEGER NOT NULL REFERENCES continents(id) ON DELETE RESTRICT,
  name_sq TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE
);

CREATE TABLE destinations (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  country_id INTEGER NOT NULL REFERENCES countries(id) ON DELETE RESTRICT,
  city TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  image_path TEXT,
  description_sq TEXT,
  is_featured INTEGER NOT NULL DEFAULT 0 CHECK (is_featured IN (0,1))
);

CREATE TABLE hotels (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  destination_id INTEGER NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  image_path TEXT,
  price_note_sq TEXT NOT NULL DEFAULT 'Çmimi dhe disponueshmëria sipas kërkesës',
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1)),
  UNIQUE(destination_id, name)
);

CREATE TABLE tour_categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name_sq TEXT NOT NULL UNIQUE,
  description_sq TEXT
);

CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  full_name TEXT,
  email TEXT NOT NULL UNIQUE,
  password_hash TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE booking_requests (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  hotel_id INTEGER NOT NULL REFERENCES hotels(id) ON DELETE RESTRICT,
  full_name TEXT NOT NULL,
  email TEXT NOT NULL,
  arrival_date TEXT NOT NULL,
  departure_date TEXT NOT NULL,
  guests INTEGER NOT NULL CHECK (guests > 0),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','confirmed','cancelled')),
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE contact_messages (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT,
  message TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_countries_continent ON countries(continent_id);
CREATE INDEX idx_destinations_country ON destinations(country_id);
CREATE INDEX idx_hotels_destination ON hotels(destination_id);
CREATE INDEX idx_booking_hotel ON booking_requests(hotel_id);
CREATE INDEX idx_booking_status ON booking_requests(status);
