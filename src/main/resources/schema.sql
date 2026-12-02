-- Schema matching the ERD: users, professionals, tip_categories, beauty_tips, appointments
-- Spring Boot runs this file on startup; IF NOT EXISTS keeps existing data intact.
-- appointments = time slots published by a professional:
--   AVAILABLE (user_id IS NULL)  ->  BOOKED (user_id = the client who booked it)

CREATE TABLE IF NOT EXISTS users (
    id            INT          NOT NULL AUTO_INCREMENT,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(120) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone         VARCHAR(20)  NULL,
    created_at    TIMESTAMP    NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_users_email UNIQUE (email)
);

CREATE TABLE IF NOT EXISTS professionals (
    id            INT          NOT NULL AUTO_INCREMENT,
    full_name     VARCHAR(100) NOT NULL,
    specialty     VARCHAR(100) NOT NULL,
    email           VARCHAR(120) NOT NULL,
    password_hash   VARCHAR(255) NOT NULL,
    clinic_location VARCHAR(150) NULL,
    license_number  VARCHAR(30)  NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_professionals_email UNIQUE (email),
    CONSTRAINT uq_professionals_license UNIQUE (license_number)
);

-- Registry of licensed professionals. A professional can register only if her license number
-- and name appear here and the license is still valid (filled by data.sql).
CREATE TABLE IF NOT EXISTS licensed_professionals (
    id             INT          NOT NULL AUTO_INCREMENT,
    license_number VARCHAR(30)  NOT NULL,
    full_name      VARCHAR(100) NOT NULL,
    specialty      VARCHAR(100) NOT NULL,
    clinic_city    VARCHAR(100) NULL,
    issued_by      VARCHAR(100) NOT NULL,
    valid_until    DATE         NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_licensed_license UNIQUE (license_number)
);

CREATE TABLE IF NOT EXISTS tip_categories (
    id          INT          NOT NULL AUTO_INCREMENT,
    title       VARCHAR(100) NOT NULL,
    description VARCHAR(255) NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_tip_categories_title UNIQUE (title)
);

CREATE TABLE IF NOT EXISTS beauty_tips (
    id                  INT          NOT NULL AUTO_INCREMENT,
    category_id         INT          NOT NULL,
    professional_id     INT          NOT NULL,
    tip_title           VARCHAR(150) NOT NULL,
    content             TEXT         NOT NULL,
    recommended_product VARCHAR(150) NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_beauty_tips_category     FOREIGN KEY (category_id)     REFERENCES tip_categories (id),
    CONSTRAINT fk_beauty_tips_professional FOREIGN KEY (professional_id) REFERENCES professionals (id)
);

CREATE TABLE IF NOT EXISTS appointments (
    id               INT          NOT NULL AUTO_INCREMENT,
    professional_id  INT          NOT NULL,
    appointment_time DATETIME     NOT NULL,
    treatment_type   VARCHAR(100) NOT NULL,
    status           ENUM('AVAILABLE', 'BOOKED') NOT NULL DEFAULT 'AVAILABLE',
    user_id          INT          NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_appointments_professional FOREIGN KEY (professional_id) REFERENCES professionals (id),
    CONSTRAINT fk_appointments_user         FOREIGN KEY (user_id)         REFERENCES users (id)
);
