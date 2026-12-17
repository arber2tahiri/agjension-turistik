-- WORLD Travel database for Neon/PostgreSQL
-- Generated from the project's current site data

BEGIN;

DROP TABLE IF EXISTS contact_messages CASCADE;
DROP TABLE IF EXISTS booking_requests CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS tour_categories CASCADE;
DROP TABLE IF EXISTS hotels CASCADE;
DROP TABLE IF EXISTS destinations CASCADE;
DROP TABLE IF EXISTS countries CASCADE;
DROP TABLE IF EXISTS continents CASCADE;

CREATE TABLE continents (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name_en TEXT NOT NULL UNIQUE,
  name_sq TEXT NOT NULL
);

CREATE TABLE countries (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  continent_id INTEGER NOT NULL REFERENCES continents(id) ON DELETE RESTRICT,
  name_sq TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE
);

CREATE TABLE destinations (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  country_id INTEGER NOT NULL REFERENCES countries(id) ON DELETE RESTRICT,
  city TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  image_path TEXT,
  description_sq TEXT,
  is_featured INTEGER NOT NULL DEFAULT 0 CHECK (is_featured IN (0,1))
);

CREATE TABLE hotels (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  destination_id INTEGER NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  image_path TEXT,
  price_note_sq TEXT NOT NULL DEFAULT 'Çmimi dhe disponueshmëria sipas kërkesës',
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1)),
  UNIQUE(destination_id, name)
);

CREATE TABLE tour_categories (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name_sq TEXT NOT NULL UNIQUE,
  description_sq TEXT
);

CREATE TABLE users (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name TEXT,
  email TEXT NOT NULL UNIQUE,
  password_hash TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE booking_requests (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  hotel_id INTEGER NOT NULL REFERENCES hotels(id) ON DELETE RESTRICT,
  full_name TEXT NOT NULL,
  email TEXT NOT NULL,
  arrival_date DATE NOT NULL,
  departure_date DATE NOT NULL,
  guests INTEGER NOT NULL CHECK (guests > 0),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','confirmed','cancelled')),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE contact_messages (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT,
  message TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_countries_continent ON countries(continent_id);
CREATE INDEX idx_destinations_country ON destinations(country_id);
CREATE INDEX idx_hotels_destination ON hotels(destination_id);
CREATE INDEX idx_booking_hotel ON booking_requests(hotel_id);
CREATE INDEX idx_booking_status ON booking_requests(status);

-- continents
INSERT INTO continents (id, name_en, name_sq) OVERRIDING SYSTEM VALUE VALUES (1, 'Europe', 'Evropë');
INSERT INTO continents (id, name_en, name_sq) OVERRIDING SYSTEM VALUE VALUES (2, 'Asia', 'Azi');
INSERT INTO continents (id, name_en, name_sq) OVERRIDING SYSTEM VALUE VALUES (3, 'America', 'Amerikë');
SELECT setval(pg_get_serial_sequence('continents','id'), 3, true);

-- countries
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (1, 1, 'Itali', 'itali');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (2, 1, 'Spanjë', 'spanje');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (3, 1, 'Holandë', 'holande');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (4, 1, 'Gjermani', 'gjermani');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (5, 2, 'Turqi', 'turqi');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (6, 1, 'Hungari', 'hungari');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (7, 3, 'SHBA', 'shba');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (8, 1, 'Francë', 'france');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (9, 2, 'Japoni', 'japoni');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (10, 3, 'Kanada', 'kanada');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (11, 2, 'Australi', 'australi');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (12, 1, 'Zvicër', 'zvicer');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (13, 1, 'Britani e Madhe', 'britani-e-madhe');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (14, 2, 'Kore e Jugut', 'kore-e-jugut');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (15, 2, 'Malajzi', 'malajzi');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (16, 2, 'Singapor', 'singapor');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (17, 2, 'Tajlandë', 'tajlande');
INSERT INTO countries (id, continent_id, name_sq, slug) OVERRIDING SYSTEM VALUE VALUES (18, 1, 'Irlandë', 'irlande');
SELECT setval(pg_get_serial_sequence('countries','id'), 18, true);

-- destinations
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (1, 1, 'Venecia', 'venecia', 'img/venecia.jpg', 'Qyteti i kanaleve, urave dhe gondolave.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (2, 2, 'Barcelona', 'barcelona', 'img/barcelona.webp', 'Arkitekturë unike, plazhe dhe jetë e gjallë.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (3, 1, 'Milano', 'milano', 'img/milano.jpg', 'Kryeqyteti i modës dhe i dizajnit evropian.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (4, 3, 'Amsterdam', 'amsterdam', 'img/amsterdam.jpg', 'Kanale piktoreske, muzeume dhe biçikleta.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (5, 4, 'Berlin', 'berlin', 'img/berlin.jpg', 'Histori, art dhe kulturë bashkëkohore.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (6, 5, 'Antalia', 'antalia', 'img/antalia.jpg', 'Det i kaltër, plazhe dhe histori mesdhetare.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (7, 6, 'Budapest', 'budapest', 'img/budapesti.webp', 'Perla e Danubit me arkitekturë madhështore.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (8, 7, 'New York', 'new-york', 'img/New-York.avif', 'Qyteti që nuk fle kurrë, plot energji e mundësi.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (9, 8, 'Paris', 'paris', 'img/Paris.jpg', 'Qyteti i dritave, artit dhe romancës.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (10, 9, 'Tokyo', 'tokyo', 'img/Tokyo.jpg', 'Traditë dhe teknologji në harmoninë më të bukur.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (11, 10, 'Toronto', 'toronto', 'img/Toronto.jpg', 'Metropol modern me kulturë shumëngjyrëshe.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (12, 11, 'Sydney', 'sydney', 'img/Sydny.jpg', 'Plazhe ikonike dhe natyrë spektakolare.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (13, 12, 'Zurich', 'zurich', 'img/Zurich.jpg', 'Qytet elegant mes liqenit dhe Alpeve.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (14, 1, 'Roma', 'roma', 'img/Rome.jpg', 'Histori antike në çdo hap që bën.', 1);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (15, 13, 'London', 'london', 'img/London33.jpg', NULL, 0);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (16, 14, 'Seul', 'seul', 'img/Suel.jpg', NULL, 0);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (17, 15, 'Kuala Lumpur', 'kuala-lumpur', 'img/Kuala.jpg', NULL, 0);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (18, 16, 'Singapor', 'singapor', 'img/Singapor.avif', NULL, 0);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (19, 17, 'Bangkok', 'bangkok', 'img/Bangoko.jpg', NULL, 0);
INSERT INTO destinations (id, country_id, city, slug, image_path, description_sq, is_featured) OVERRIDING SYSTEM VALUE VALUES (20, 18, 'Dublin', 'dublin', 'img/dublin.jpeg', NULL, 0);
SELECT setval(pg_get_serial_sequence('destinations','id'), 20, true);

-- hotels
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (1, 1, 'NH Collection Venezia Grand Hotel Palazzo dei Dogi', 'img/venecia.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (2, 2, 'NH Collection Barcelona Calderón', 'img/barcelona.webp', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (3, 3, 'NH Collection Milano President', 'img/milano.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (4, 4, 'Anantara Grand Krasnapolsky', 'img/amsterdam.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (5, 5, 'NH Collection Berlin Mitte Friedrichstrasse', 'img/berlin.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (6, 6, 'Lara Barut Collection', 'img/antalia.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (7, 7, 'Hotelet NH në Budapest', 'img/budapesti.webp', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (8, 8, 'NH Collection New York Madison Avenue', 'img/New-York.avif', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (9, 9, 'InterContinental Paris Le Grand', 'img/Paris.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (10, 10, 'Keio Plaza Hotel Tokyo Premier Grand', 'img/Tokyo.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (11, 11, 'X Toronto by Library Collection', 'img/Toronto.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (12, 12, 'Crown Towers Sydney', 'img/Sydny.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (13, 13, 'Park Hyatt Zurich', 'img/Zurich.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (14, 14, 'NH Collection Roma Fori Imperiali', 'img/Rome.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (15, 15, 'nhow London', 'img/London33.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (16, 16, 'The Westin Josun Seoul', 'img/Suel.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (17, 17, 'The Ruma Hotel and Residences', 'img/Kuala.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (18, 18, 'Four Seasons Hotel Singapore', 'img/Singapor.avif', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (19, 19, 'Sindhorn Kempinski Hotel Bangkok', 'img/Bangoko.jpg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
INSERT INTO hotels (id, destination_id, name, image_path, price_note_sq, is_active) OVERRIDING SYSTEM VALUE VALUES (20, 20, 'The Marker Hotel', 'img/dublin.jpeg', 'Çmimi dhe disponueshmëria sipas kërkesës', 1);
SELECT setval(pg_get_serial_sequence('hotels','id'), 20, true);

-- tour_categories
INSERT INTO tour_categories (id, name_sq, description_sq) OVERRIDING SYSTEM VALUE VALUES (1, 'Tura kulturore', 'Qytete historike, muzeume dhe trashëgimi kulturore.');
INSERT INTO tour_categories (id, name_sq, description_sq) OVERRIDING SYSTEM VALUE VALUES (2, 'Tura aventuriere', 'Itinerare për ata që duan të eksplorojnë, me siguri maksimale.');
INSERT INTO tour_categories (id, name_sq, description_sq) OVERRIDING SYSTEM VALUE VALUES (3, 'Tura natyrore', 'Male, liqene dhe bregdet: eksperienca autentike në natyrë.');
SELECT setval(pg_get_serial_sequence('tour_categories','id'), 3, true);

COMMIT;
