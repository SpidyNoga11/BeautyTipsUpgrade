-- =====================================================================
-- One-time migration for an EXISTING MySQL database
-- (tables that were created by the previous version of the project).
-- New installations do NOT need this file: schema.sql creates everything.
--
-- What it changes:
--   1. professionals: adds email + password_hash (professional login – user requirement 5)
--   2. appointments.status: CONFIRMED/CANCELLED/COMPLETED  ->  AVAILABLE/BOOKED
--      (slots published by professionals – system requirements 3.1–3.3)
--
-- Run it once in MySQL Workbench on your database. Back up the data first.
-- =====================================================================

-- ---------- 1. professionals: login columns ----------
ALTER TABLE professionals ADD COLUMN email         VARCHAR(120) NULL;
ALTER TABLE professionals ADD COLUMN password_hash VARCHAR(255) NULL;

-- Temporary credentials for existing professionals:
--   email    = pro<id>@example.com   (e.g. pro1@example.com)
--   password = 123456                (BCrypt hash below)
-- Change them afterwards to the real email/password of each professional.
UPDATE professionals
SET email         = CONCAT('pro', id, '@example.com'),
    password_hash = '$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222'
WHERE email IS NULL;

ALTER TABLE professionals MODIFY COLUMN email         VARCHAR(120) NOT NULL;
ALTER TABLE professionals MODIFY COLUMN password_hash VARCHAR(255) NOT NULL;
ALTER TABLE professionals ADD CONSTRAINT uq_professionals_email UNIQUE (email);

-- ---------- 2. appointments: AVAILABLE / BOOKED ----------
-- 2a. temporarily allow both the old and the new values
ALTER TABLE appointments
    MODIFY COLUMN status ENUM('CONFIRMED', 'CANCELLED', 'COMPLETED', 'AVAILABLE', 'BOOKED') NOT NULL;

-- 2b. convert the existing rows
UPDATE appointments SET status = 'BOOKED' WHERE status IN ('CONFIRMED', 'COMPLETED');
DELETE FROM appointments WHERE status = 'CANCELLED';          -- cancelled bookings are not slots
UPDATE appointments SET status = 'AVAILABLE' WHERE user_id IS NULL;

-- 2c. keep only the new values
ALTER TABLE appointments
    MODIFY COLUMN status ENUM('AVAILABLE', 'BOOKED') NOT NULL DEFAULT 'AVAILABLE';
