-- ============================================================
-- Denormalise bookings so the public booking form can write
-- without needing access to the (locked) customers/vehicles tables.
-- Adds customer_*/vehicle_* columns directly on bookings and makes
-- the FK columns nullable.
-- ============================================================

ALTER TABLE bookings
  ADD COLUMN IF NOT EXISTS customer_name  VARCHAR(255),
  ADD COLUMN IF NOT EXISTS customer_email VARCHAR(255),
  ADD COLUMN IF NOT EXISTS customer_phone VARCHAR(40),
  ADD COLUMN IF NOT EXISTS vehicle_make   VARCHAR(100),
  ADD COLUMN IF NOT EXISTS vehicle_model  VARCHAR(100),
  ADD COLUMN IF NOT EXISTS vehicle_year   SMALLINT,
  ADD COLUMN IF NOT EXISTS license_plate  VARCHAR(20);

-- Make the FK columns nullable so anon inserts can skip them.
ALTER TABLE bookings ALTER COLUMN customer_id DROP NOT NULL;

-- Helpful index for admin lookups by customer email.
CREATE INDEX IF NOT EXISTS bookings_customer_email_idx ON bookings (customer_email);
