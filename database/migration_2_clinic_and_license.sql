-- =====================================================================
-- Migration 2 – for an EXISTING MySQL database (run once in MySQL Workbench).
-- Adds clinic location + license number to professionals.
--
-- The registry table licensed_professionals is created and filled AUTOMATICALLY
-- when the application starts (schema.sql + data.sql) – nothing to do for it here.
--
-- If a line fails with error 1060 / 1061 ("Duplicate ...") it already exists – that is OK.
-- =====================================================================

USE beauty_app;   -- change to the name of your database

ALTER TABLE professionals ADD COLUMN clinic_location VARCHAR(150) NULL;
ALTER TABLE professionals ADD COLUMN license_number  VARCHAR(30)  NULL;
ALTER TABLE professionals ADD CONSTRAINT uq_professionals_license UNIQUE (license_number);
