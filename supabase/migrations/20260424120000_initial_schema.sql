-- ============================================================
-- DPF Cleaning — initial Supabase schema
-- Imported from database/migrations/schema.postgres.sql with
-- RLS + policies added per Vibe Builder's requirements.
-- ============================================================

-- Drop in reverse-dependency order (CASCADE handles FKs cleanly).
DROP TABLE IF EXISTS reviews               CASCADE;
DROP TABLE IF EXISTS contact_messages      CASCADE;
DROP TABLE IF EXISTS bookings              CASCADE;
DROP TABLE IF EXISTS vehicles              CASCADE;
DROP TABLE IF EXISTS customers             CASCADE;
DROP TABLE IF EXISTS services              CASCADE;
DROP TABLE IF EXISTS sessions              CASCADE;
DROP TABLE IF EXISTS password_reset_tokens CASCADE;
DROP TABLE IF EXISTS users                 CASCADE;

DROP TYPE IF EXISTS user_role          CASCADE;
DROP TYPE IF EXISTS booking_status     CASCADE;
DROP TYPE IF EXISTS contact_msg_status CASCADE;

-- --------------------------------------------------------
-- Enums
-- --------------------------------------------------------
CREATE TYPE user_role          AS ENUM ('admin','technician','staff');
CREATE TYPE booking_status     AS ENUM ('pending','confirmed','in_progress','completed','cancelled');
CREATE TYPE contact_msg_status AS ENUM ('new','read','replied','archived');

-- --------------------------------------------------------
-- Shared trigger to keep updated_at in sync
-- --------------------------------------------------------
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================
-- users  (server-side only — service_role bypasses RLS;
--        no public/auth access)
-- ============================================================
CREATE TABLE users (
  id                BIGSERIAL PRIMARY KEY,
  name              VARCHAR(255) NOT NULL,
  email             VARCHAR(255) NOT NULL UNIQUE,
  email_verified_at TIMESTAMPTZ NULL,
  password          VARCHAR(255) NOT NULL,
  role              user_role   NOT NULL DEFAULT 'staff',
  remember_token    VARCHAR(100) NULL,
  created_at        TIMESTAMPTZ  NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ  NULL DEFAULT NOW()
);
CREATE TRIGGER users_set_updated_at
  BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- password_reset_tokens (server-side only)
-- ============================================================
CREATE TABLE password_reset_tokens (
  email      VARCHAR(255) NOT NULL PRIMARY KEY,
  token      VARCHAR(255) NOT NULL,
  created_at TIMESTAMPTZ  NULL DEFAULT NOW()
);

-- ============================================================
-- sessions (server-side only)
-- ============================================================
CREATE TABLE sessions (
  id            VARCHAR(255) NOT NULL PRIMARY KEY,
  user_id       BIGINT       NULL,
  ip_address    VARCHAR(45)  NULL,
  user_agent    TEXT         NULL,
  payload       TEXT         NOT NULL,
  last_activity INTEGER      NOT NULL
);
CREATE INDEX sessions_user_id_idx       ON sessions (user_id);
CREATE INDEX sessions_last_activity_idx ON sessions (last_activity);

-- ============================================================
-- services (public read; no public writes)
-- ============================================================
CREATE TABLE services (
  id               BIGSERIAL    PRIMARY KEY,
  slug             VARCHAR(255) NOT NULL UNIQUE,
  name             VARCHAR(255) NOT NULL,
  description      TEXT         NOT NULL,
  price_from       NUMERIC(10,2) NULL,
  icon             VARCHAR(20)  NULL,
  duration_minutes INTEGER      NOT NULL DEFAULT 60 CHECK (duration_minutes >= 0),
  is_active        BOOLEAN      NOT NULL DEFAULT TRUE,
  sort_order       INTEGER      NOT NULL DEFAULT 0  CHECK (sort_order >= 0),
  created_at       TIMESTAMPTZ  NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ  NULL DEFAULT NOW()
);
CREATE TRIGGER services_set_updated_at
  BEFORE UPDATE ON services
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- customers (server-side only)
-- ============================================================
CREATE TABLE customers (
  id         BIGSERIAL    PRIMARY KEY,
  name       VARCHAR(255) NOT NULL,
  email      VARCHAR(255) NOT NULL,
  phone      VARCHAR(40)  NULL,
  company    VARCHAR(255) NULL,
  address    TEXT         NULL,
  created_at TIMESTAMPTZ  NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ  NULL DEFAULT NOW(),
  CONSTRAINT customers_email_phone_uq UNIQUE (email, phone)
);
CREATE INDEX customers_email_idx ON customers (email);
CREATE TRIGGER customers_set_updated_at
  BEFORE UPDATE ON customers
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- vehicles (server-side only)
-- ============================================================
CREATE TABLE vehicles (
  id            BIGSERIAL    PRIMARY KEY,
  customer_id   BIGINT       NOT NULL,
  make          VARCHAR(255) NULL,
  model         VARCHAR(255) NULL,
  year          SMALLINT     NULL CHECK (year IS NULL OR year >= 0),
  vin           VARCHAR(32)  NULL,
  license_plate VARCHAR(20)  NULL,
  engine        VARCHAR(255) NULL,
  mileage       INTEGER      NULL CHECK (mileage IS NULL OR mileage >= 0),
  created_at    TIMESTAMPTZ  NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ  NULL DEFAULT NOW(),
  CONSTRAINT vehicles_customer_fk FOREIGN KEY (customer_id)
    REFERENCES customers(id) ON DELETE CASCADE
);
CREATE INDEX vehicles_vin_idx ON vehicles (vin);
CREATE TRIGGER vehicles_set_updated_at
  BEFORE UPDATE ON vehicles
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- bookings (public can INSERT a booking from the website; reads
--          require an authenticated session)
-- ============================================================
CREATE TABLE bookings (
  id             BIGSERIAL      PRIMARY KEY,
  reference      VARCHAR(16)    NOT NULL UNIQUE,
  customer_id    BIGINT         NOT NULL,
  vehicle_id     BIGINT         NULL,
  service_id     BIGINT         NOT NULL,
  preferred_date DATE           NOT NULL,
  preferred_time TIME           NULL,
  status         booking_status NOT NULL DEFAULT 'pending',
  notes          TEXT           NULL,
  internal_notes TEXT           NULL,
  quoted_price   NUMERIC(10,2)  NULL,
  final_price    NUMERIC(10,2)  NULL,
  confirmed_at   TIMESTAMPTZ    NULL,
  completed_at   TIMESTAMPTZ    NULL,
  created_at     TIMESTAMPTZ    NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ    NULL DEFAULT NOW(),
  CONSTRAINT bookings_customer_fk FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
  CONSTRAINT bookings_vehicle_fk  FOREIGN KEY (vehicle_id)  REFERENCES vehicles(id)  ON DELETE SET NULL,
  CONSTRAINT bookings_service_fk  FOREIGN KEY (service_id)  REFERENCES services(id)
);
CREATE INDEX bookings_status_idx      ON bookings (status);
CREATE INDEX bookings_date_status_idx ON bookings (preferred_date, status);
CREATE TRIGGER bookings_set_updated_at
  BEFORE UPDATE ON bookings
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- contact_messages (public INSERT from contact form; auth read)
-- ============================================================
CREATE TABLE contact_messages (
  id         BIGSERIAL          PRIMARY KEY,
  name       VARCHAR(255)       NOT NULL,
  email      VARCHAR(255)       NOT NULL,
  phone      VARCHAR(40)        NULL,
  subject    VARCHAR(255)       NULL,
  message    TEXT               NOT NULL,
  status     contact_msg_status NOT NULL DEFAULT 'new',
  ip_address VARCHAR(45)        NULL,
  user_agent VARCHAR(255)       NULL,
  replied_at TIMESTAMPTZ        NULL,
  created_at TIMESTAMPTZ        NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ        NULL DEFAULT NOW()
);
CREATE INDEX contact_messages_email_idx  ON contact_messages (email);
CREATE INDEX contact_messages_status_idx ON contact_messages (status);
CREATE TRIGGER contact_messages_set_updated_at
  BEFORE UPDATE ON contact_messages
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- reviews (public can read approved reviews + insert pending;
--         auth can read all)
-- ============================================================
CREATE TABLE reviews (
  id          BIGSERIAL    PRIMARY KEY,
  booking_id  BIGINT       NULL,
  author_name VARCHAR(255) NOT NULL,
  author_role VARCHAR(255) NULL,
  rating      SMALLINT     NOT NULL CHECK (rating BETWEEN 0 AND 5),
  body        TEXT         NOT NULL,
  is_approved BOOLEAN      NOT NULL DEFAULT FALSE,
  is_featured BOOLEAN      NOT NULL DEFAULT FALSE,
  created_at  TIMESTAMPTZ  NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ  NULL DEFAULT NOW(),
  CONSTRAINT reviews_booking_fk FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE SET NULL
);
CREATE INDEX reviews_approved_idx ON reviews (is_approved);
CREATE TRIGGER reviews_set_updated_at
  BEFORE UPDATE ON reviews
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- Row Level Security + policies
-- ============================================================

-- users: RLS enabled, no permissive policies. service_role bypasses RLS,
-- so the dashboard / Edge Functions can still operate. anon + authenticated
-- get nothing — auth lives in Supabase Auth (auth.users), not this table.
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
CREATE POLICY users_no_public_access ON users FOR ALL TO anon, authenticated USING (false) WITH CHECK (false);

ALTER TABLE password_reset_tokens ENABLE ROW LEVEL SECURITY;
CREATE POLICY password_reset_tokens_no_public_access ON password_reset_tokens FOR ALL TO anon, authenticated USING (false) WITH CHECK (false);

ALTER TABLE sessions ENABLE ROW LEVEL SECURITY;
CREATE POLICY sessions_no_public_access ON sessions FOR ALL TO anon, authenticated USING (false) WITH CHECK (false);

-- services: catalogue is public read, only authenticated users can change it.
ALTER TABLE services ENABLE ROW LEVEL SECURITY;
CREATE POLICY services_public_read ON services FOR SELECT TO anon, authenticated USING (is_active = TRUE);
CREATE POLICY services_auth_write  ON services FOR ALL    TO authenticated USING (true) WITH CHECK (true);

-- customers: server-only (booking endpoint runs as service_role)
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
CREATE POLICY customers_no_public_access ON customers FOR ALL TO anon, authenticated USING (false) WITH CHECK (false);

-- vehicles: server-only
ALTER TABLE vehicles ENABLE ROW LEVEL SECURITY;
CREATE POLICY vehicles_no_public_access ON vehicles FOR ALL TO anon, authenticated USING (false) WITH CHECK (false);

-- bookings: anyone can submit a booking (form), only auth can read
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
CREATE POLICY bookings_public_insert ON bookings FOR INSERT TO anon, authenticated WITH CHECK (status = 'pending');
CREATE POLICY bookings_auth_read     ON bookings FOR SELECT TO authenticated USING (true);
CREATE POLICY bookings_auth_update   ON bookings FOR UPDATE TO authenticated USING (true) WITH CHECK (true);

-- contact_messages: anyone submits, only auth reads
ALTER TABLE contact_messages ENABLE ROW LEVEL SECURITY;
CREATE POLICY contact_messages_public_insert ON contact_messages FOR INSERT TO anon, authenticated WITH CHECK (status = 'new');
CREATE POLICY contact_messages_auth_read     ON contact_messages FOR SELECT TO authenticated USING (true);
CREATE POLICY contact_messages_auth_update   ON contact_messages FOR UPDATE TO authenticated USING (true) WITH CHECK (true);

-- reviews: public reads APPROVED reviews + can submit pending; auth full
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
CREATE POLICY reviews_public_read    ON reviews FOR SELECT TO anon, authenticated USING (is_approved = TRUE);
CREATE POLICY reviews_public_insert  ON reviews FOR INSERT TO anon, authenticated WITH CHECK (is_approved = FALSE AND is_featured = FALSE);
CREATE POLICY reviews_auth_read_all  ON reviews FOR SELECT TO authenticated USING (true);
CREATE POLICY reviews_auth_update    ON reviews FOR UPDATE TO authenticated USING (true) WITH CHECK (true);

-- ============================================================
-- Seed data
-- ============================================================
INSERT INTO services (slug, name, description, price_from, icon, duration_minutes, is_active, sort_order, created_at, updated_at) VALUES
  ('cleaning',    'DPF Deep Cleaning',    'Thermal & ultrasonic filter cleaning.',           249.00, '🧼', 240, TRUE, 1, NOW(), NOW()),
  ('diagnostics', 'Diagnostics',          'Full ECU scan and pressure-sensor analysis.',      89.00, '🔧',  60, TRUE, 2, NOW(), NOW()),
  ('regeneration','Forced Regeneration',  'Professional active regeneration cycle.',         149.00, '🔥', 120, TRUE, 3, NOW(), NOW()),
  ('flow-test',   'DPF Flow Testing',     'Back-pressure and flow testing with PDF report.',  59.00, '🧪',  45, TRUE, 4, NOW(), NOW()),
  ('sensors',     'Sensor & EGR Service', 'Sensor replacement and EGR cleaning.',            129.00, '🛠️',  90, TRUE, 5, NOW(), NOW()),
  ('fleet',       'Fleet Servicing',      'Custom pricing for 5+ vehicle fleets.',             NULL, '🚚',   0, TRUE, 6, NOW(), NOW());
