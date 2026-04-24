-- ============================================================
-- DPF Cleaning — portable SQL schema (MySQL / MariaDB)
-- Equivalent to the Laravel migrations in this folder.
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS contact_messages;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS vehicles;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS sessions;
DROP TABLE IF EXISTS password_reset_tokens;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

-- --------------------------------------------------------
-- users / auth
-- --------------------------------------------------------
CREATE TABLE users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  email_verified_at TIMESTAMP NULL,
  password VARCHAR(255) NOT NULL,
  role ENUM('admin','technician','staff') NOT NULL DEFAULT 'staff',
  remember_token VARCHAR(100) NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL
) ENGINE=InnoDB;

CREATE TABLE password_reset_tokens (
  email VARCHAR(255) NOT NULL PRIMARY KEY,
  token VARCHAR(255) NOT NULL,
  created_at TIMESTAMP NULL
) ENGINE=InnoDB;

CREATE TABLE sessions (
  id VARCHAR(255) NOT NULL PRIMARY KEY,
  user_id BIGINT UNSIGNED NULL,
  ip_address VARCHAR(45) NULL,
  user_agent TEXT NULL,
  payload LONGTEXT NOT NULL,
  last_activity INT NOT NULL,
  INDEX sessions_user_id_idx (user_id),
  INDEX sessions_last_activity_idx (last_activity)
) ENGINE=InnoDB;

-- --------------------------------------------------------
-- services
-- --------------------------------------------------------
CREATE TABLE services (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  slug VARCHAR(255) NOT NULL UNIQUE,
  name VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  price_from DECIMAL(10,2) NULL,
  icon VARCHAR(20) NULL,
  duration_minutes INT UNSIGNED NOT NULL DEFAULT 60,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  sort_order INT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL
) ENGINE=InnoDB;

-- --------------------------------------------------------
-- customers
-- --------------------------------------------------------
CREATE TABLE customers (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(40) NULL,
  company VARCHAR(255) NULL,
  address TEXT NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  INDEX customers_email_idx (email),
  UNIQUE KEY customers_email_phone_uq (email, phone)
) ENGINE=InnoDB;

-- --------------------------------------------------------
-- vehicles
-- --------------------------------------------------------
CREATE TABLE vehicles (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  customer_id BIGINT UNSIGNED NOT NULL,
  make VARCHAR(255) NULL,
  model VARCHAR(255) NULL,
  year SMALLINT UNSIGNED NULL,
  vin VARCHAR(32) NULL,
  license_plate VARCHAR(20) NULL,
  engine VARCHAR(255) NULL,
  mileage INT UNSIGNED NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  INDEX vehicles_vin_idx (vin),
  CONSTRAINT vehicles_customer_fk FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- --------------------------------------------------------
-- bookings
-- --------------------------------------------------------
CREATE TABLE bookings (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  reference VARCHAR(16) NOT NULL UNIQUE,
  customer_id BIGINT UNSIGNED NOT NULL,
  vehicle_id BIGINT UNSIGNED NULL,
  service_id BIGINT UNSIGNED NOT NULL,
  preferred_date DATE NOT NULL,
  preferred_time TIME NULL,
  status ENUM('pending','confirmed','in_progress','completed','cancelled') NOT NULL DEFAULT 'pending',
  notes TEXT NULL,
  internal_notes TEXT NULL,
  quoted_price DECIMAL(10,2) NULL,
  final_price DECIMAL(10,2) NULL,
  confirmed_at TIMESTAMP NULL,
  completed_at TIMESTAMP NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  INDEX bookings_status_idx (status),
  INDEX bookings_date_status_idx (preferred_date, status),
  CONSTRAINT bookings_customer_fk FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
  CONSTRAINT bookings_vehicle_fk  FOREIGN KEY (vehicle_id)  REFERENCES vehicles(id)  ON DELETE SET NULL,
  CONSTRAINT bookings_service_fk  FOREIGN KEY (service_id)  REFERENCES services(id)
) ENGINE=InnoDB;

-- --------------------------------------------------------
-- contact_messages
-- --------------------------------------------------------
CREATE TABLE contact_messages (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(40) NULL,
  subject VARCHAR(255) NULL,
  message TEXT NOT NULL,
  status ENUM('new','read','replied','archived') NOT NULL DEFAULT 'new',
  ip_address VARCHAR(45) NULL,
  user_agent VARCHAR(255) NULL,
  replied_at TIMESTAMP NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  INDEX contact_messages_email_idx (email),
  INDEX contact_messages_status_idx (status)
) ENGINE=InnoDB;

-- --------------------------------------------------------
-- reviews
-- --------------------------------------------------------
CREATE TABLE reviews (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  booking_id BIGINT UNSIGNED NULL,
  author_name VARCHAR(255) NOT NULL,
  author_role VARCHAR(255) NULL,
  rating TINYINT UNSIGNED NOT NULL,
  body TEXT NOT NULL,
  is_approved TINYINT(1) NOT NULL DEFAULT 0,
  is_featured TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  INDEX reviews_approved_idx (is_approved),
  CONSTRAINT reviews_booking_fk FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- --------------------------------------------------------
-- seed data
-- --------------------------------------------------------
INSERT INTO services (slug, name, description, price_from, icon, duration_minutes, is_active, sort_order, created_at, updated_at) VALUES
  ('cleaning',    'DPF Deep Cleaning',    'Thermal & ultrasonic filter cleaning.',         249.00, '🧼', 240, 1, 1, NOW(), NOW()),
  ('diagnostics', 'Diagnostics',          'Full ECU scan and pressure-sensor analysis.',    89.00, '🔧',  60, 1, 2, NOW(), NOW()),
  ('regeneration','Forced Regeneration',  'Professional active regeneration cycle.',       149.00, '🔥', 120, 1, 3, NOW(), NOW()),
  ('flow-test',   'DPF Flow Testing',     'Back-pressure and flow testing with PDF report.',59.00, '🧪',  45, 1, 4, NOW(), NOW()),
  ('sensors',     'Sensor & EGR Service', 'Sensor replacement and EGR cleaning.',          129.00, '🛠️', 90, 1, 5, NOW(), NOW()),
  ('fleet',       'Fleet Servicing',      'Custom pricing for 5+ vehicle fleets.',           NULL, '🚚',   0, 1, 6, NOW(), NOW());
