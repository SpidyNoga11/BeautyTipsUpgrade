-- =====================================================================
--  skincare_db.sql: סקריפט מלא למסד הנתונים של "העור שלי" (MySQL 8)
--
--  מה הסקריפט עושה:
--    1. יוצר את מסד הנתונים beauty_app (אם הוא לא קיים).
--    2. בונה את 6 הטבלאות (בדיוק כמו src/main/resources/schema.sql).
--    3. ממלא את מאגר אנשי המקצוע המורשים (כמו src/main/resources/data.sql).
--    4. ממלא נתוני דמה (כמו database/demo_data.sql): קטגוריות, אנשי מקצוע,
--       לקוחות, עצות, חלונות זמן פנויים לשבועיים הקרובים ותורים שנקבעו.
--
--  בטוח להריץ שוב ושוב: הסקריפט לא מוחק כלום, ולא יוצר כפילויות.
--  להרצה ב-MySQL Workbench: File > Open SQL Script > Execute (⚡)
--  או משורת הפקודה:  mysql -u root -p < database/skincare_db.sql
--
--  כניסה לאפליקציה (הסיסמה של כולם: 123456)
--    לקוחות:       shira@example.com, maya.k@example.com, liat@example.com
--    אנשי מקצוע:   dana@example.com, michal@example.com, yael@example.com, hila@example.com
-- =====================================================================

CREATE DATABASE IF NOT EXISTS beauty_app DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE beauty_app;

-- =====================================================================
-- חלק 1: מבנה הטבלאות
-- =====================================================================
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

-- =====================================================================
-- חלק 2: מאגר אנשי המקצוע המורשים
-- =====================================================================
-- Registry of LICENSED professionals (fictional demo data).
-- When a professional registers, the app checks the license number and the name against this table.
-- (In the future this check can be replaced by a search in an official registry / Google.)
-- Runs on every startup; INSERT IGNORE skips rows that already exist (license_number is UNIQUE).

INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2019-10452', 'דנה לוי', 'קוסמטיקאית מוסמכת – עור שומני ואקנה', 'תל אביב', 'רשות ההסמכה לקוסמטיקה', DATE '2028-12-31');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2012-33871', 'ד"ר מיכל כהן', 'רופאת עור – עור רגיש ויבש', 'ירושלים', 'משרד הבריאות', DATE '2030-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('PMC-2017-20311', 'יעל אברהם', 'קוסמטיקאית פרא-רפואית – טיפולי פנים', 'חיפה', 'רשות ההסמכה לקוסמטיקה', DATE '2027-09-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2020-11873', 'נועה פרידמן', 'קוסמטיקאית – טיפולי אנטי-אייג''ינג', 'רמת גן', 'רשות ההסמכה לקוסמטיקה', DATE '2029-03-31');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2015-35102', 'ד"ר רונית שפירא', 'רופאת עור – אקנה ופיגמנטציה', 'פתח תקווה', 'משרד הבריאות', DATE '2031-01-31');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('PMC-2018-21456', 'הילה מזרחי', 'קוסמטיקאית פרא-רפואית – עור רגיש ורוזציאה', 'באר שבע', 'רשות ההסמכה לקוסמטיקה', DATE '2028-05-31');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2021-12690', 'מאיה גולן', 'קוסמטיקאית – טיפוח עור לנערות', 'ראשון לציון', 'רשות ההסמכה לקוסמטיקה', DATE '2029-11-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2016-09877', 'שני ביטון', 'קוסמטיקאית – פילינג וניקוי עמוק', 'נתניה', 'רשות ההסמכה לקוסמטיקה', DATE '2027-07-31');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2010-05521', 'אורית דהן', 'קוסמטיקאית – טיפולי פנים', 'חולון', 'רשות ההסמכה לקוסמטיקה', DATE '2023-12-31');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2008-29004', 'ד"ר אבי כץ', 'רופא עור – כללי', 'הרצליה', 'משרד הבריאות', DATE '2024-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2009-36911', 'תמר שלום', 'קוסמטיקאית – עור שומני ואקנה', 'ירושלים', 'רשות ההסמכה לקוסמטיקה', DATE '2029-03-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2015-12972', 'ד"ר דנית מזרחי', 'רופאת עור – ילדים ונוער', 'באר שבע', 'משרד הבריאות', DATE '2030-03-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2020-17244', 'טל לוי', 'קוסמטיקאית מוסמכת – טיפולי פנים', 'בת ים', 'רשות ההסמכה לקוסמטיקה', DATE '2031-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2017-28358', 'ד"ר רחל קדוש', 'רופאת עור – אקנה', 'ראשון לציון', 'משרד הבריאות', DATE '2027-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('PMC-2009-16748', 'ליאת קדוש', 'קוסמטיקאית – טיפוח לנערות', 'הרצליה', 'רשות ההסמכה לקוסמטיקה', DATE '2032-12-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2017-36030', 'רוני גבאי', 'קוסמטיקאית – עור יבש', 'נצרת', 'רשות ההסמכה לקוסמטיקה', DATE '2032-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('PMC-2018-24707', 'יערה גרינברג', 'קוסמטיקאית – טיפולי אנטי-אייג''ינג', 'מודיעין', 'רשות ההסמכה לקוסמטיקה', DATE '2031-03-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2012-23818', 'ליה חדד', 'קוסמטיקאית מוסמכת – טיפולי פנים', 'רמת גן', 'רשות ההסמכה לקוסמטיקה', DATE '2032-03-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2022-37524', 'מיכל אוחיון', 'קוסמטיקאית – עור שומני ואקנה', 'ירושלים', 'רשות ההסמכה לקוסמטיקה', DATE '2029-12-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2022-33482', 'סיון ברק', 'קוסמטיקאית פרא-רפואית – טיפולי פילינג', 'הרצליה', 'רשות ההסמכה לקוסמטיקה', DATE '2032-09-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2023-17150', 'מיכל פרץ', 'קוסמטיקאית – טיפולי אנטי-אייג''ינג', 'אשקלון', 'רשות ההסמכה לקוסמטיקה', DATE '2028-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2013-23161', 'יערה מזרחי', 'קוסמטיקאית – טיפולי אנטי-אייג''ינג', 'קריית שמונה', 'רשות ההסמכה לקוסמטיקה', DATE '2028-12-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2020-14945', 'לירון רוזן', 'קוסמטיקאית – עור שומני ואקנה', 'עפולה', 'רשות ההסמכה לקוסמטיקה', DATE '2028-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2013-18609', 'ד"ר יערה אשכנזי', 'רופאת עור – עור רגיש ורוזציאה', 'רעננה', 'משרד הבריאות', DATE '2027-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('PMC-2012-38154', 'טל חדד', 'קוסמטיקאית מוסמכת – טיפולי פנים', 'אשקלון', 'רשות ההסמכה לקוסמטיקה', DATE '2030-12-31');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2020-16245', 'יערה ברק', 'קוסמטיקאית – עור שומני ואקנה', 'ראשון לציון', 'רשות ההסמכה לקוסמטיקה', DATE '2028-12-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('PMC-2008-14956', 'אלה פרץ', 'קוסמטיקאית – עור שומני ואקנה', 'נתניה', 'רשות ההסמכה לקוסמטיקה', DATE '2029-03-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2016-29735', 'תמר ברק', 'קוסמטיקאית – עור רגיש', 'כפר סבא', 'רשות ההסמכה לקוסמטיקה', DATE '2030-03-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2023-12814', 'רוני אוחיון', 'קוסמטיקאית – עור יבש', 'כפר סבא', 'רשות ההסמכה לקוסמטיקה', DATE '2027-09-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2008-27309', 'שירן סויסה', 'קוסמטיקאית – עור רגיש', 'אילת', 'רשות ההסמכה לקוסמטיקה', DATE '2028-03-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('PMC-2016-22016', 'אפרת וקנין', 'קוסמטיקאית – עור יבש', 'אילת', 'רשות ההסמכה לקוסמטיקה', DATE '2029-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2014-36413', 'ד"ר איילת זילברמן', 'רופאת עור – אקנה', 'מודיעין', 'משרד הבריאות', DATE '2030-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2008-25474', 'נגה כהן', 'קוסמטיקאית – טיפולי אנטי-אייג''ינג', 'הוד השרון', 'רשות ההסמכה לקוסמטיקה', DATE '2028-09-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2015-17433', 'לירון מזרחי', 'קוסמטיקאית – טיפוח לנערות', 'כפר סבא', 'רשות ההסמכה לקוסמטיקה', DATE '2028-09-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2008-39792', 'חן אלון', 'קוסמטיקאית – עור רגיש', 'אשקלון', 'רשות ההסמכה לקוסמטיקה', DATE '2032-03-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2023-24218', 'ליה אברהם', 'קוסמטיקאית – עור רגיש', 'אשקלון', 'רשות ההסמכה לקוסמטיקה', DATE '2027-12-31');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2013-14162', 'ליאת נחום', 'קוסמטיקאית מוסמכת – טיפולי פנים', 'טבריה', 'רשות ההסמכה לקוסמטיקה', DATE '2028-12-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2019-27978', 'יערה רוזן', 'קוסמטיקאית – עור יבש', 'מודיעין', 'רשות ההסמכה לקוסמטיקה', DATE '2027-03-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2014-10917', 'תמר יוסף', 'קוסמטיקאית – טיפולי אנטי-אייג''ינג', 'נצרת', 'רשות ההסמכה לקוסמטיקה', DATE '2028-09-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2012-39819', 'סהר יוסף', 'קוסמטיקאית – עור רגיש', 'רעננה', 'רשות ההסמכה לקוסמטיקה', DATE '2030-12-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2022-35444', 'ד"ר אנה כהן', 'רופאת עור – אקנה', 'אשדוד', 'משרד הבריאות', DATE '2031-03-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2011-28234', 'ד"ר מיכל נחום', 'רופאת עור – כללי', 'רעננה', 'משרד הבריאות', DATE '2029-12-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2009-35305', 'ד"ר עדי אזולאי', 'רופאת עור – כללי', 'חיפה', 'משרד הבריאות', DATE '2031-12-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('PMC-2014-19082', 'מיכל סויסה', 'קוסמטיקאית – טיפוח לנערות', 'קריית שמונה', 'רשות ההסמכה לקוסמטיקה', DATE '2031-12-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('PMC-2016-39253', 'חן שטרן', 'קוסמטיקאית פרא-רפואית – צלקות ופיגמנטציה', 'ראשון לציון', 'רשות ההסמכה לקוסמטיקה', DATE '2030-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2015-12396', 'קרן מזרחי', 'קוסמטיקאית פרא-רפואית – צלקות ופיגמנטציה', 'פתח תקווה', 'רשות ההסמכה לקוסמטיקה', DATE '2032-09-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2019-18293', 'הדס רוזן', 'קוסמטיקאית – עור יבש', 'אשקלון', 'רשות ההסמכה לקוסמטיקה', DATE '2030-06-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('COS-2015-33144', 'שירן רוזן', 'קוסמטיקאית פרא-רפואית – טיפולי פילינג', 'בת ים', 'רשות ההסמכה לקוסמטיקה', DATE '2031-12-30');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2019-10638', 'ד"ר קרן מזרחי', 'רופאת עור – עור רגיש ורוזציאה', 'קריית שמונה', 'משרד הבריאות', DATE '2031-12-31');
INSERT IGNORE INTO licensed_professionals (license_number, full_name, specialty, clinic_city, issued_by, valid_until) VALUES ('MD-2017-26785', 'ד"ר קרן סויסה', 'רופאת עור – כללי', 'חיפה', 'משרד הבריאות', DATE '2027-06-30');

-- =====================================================================
-- חלק 3: נתוני דמה (MOCK DATA)
-- =====================================================================
-- =====================================================================
-- DEMO DATA – run in MySQL Workbench (after migration_2_clinic_and_license.sql).
-- Fills: categories, professionals (with clinic + license), clients, tips,
--        free slots for the next 2 weeks (Sun–Thu) and a few booked appointments.
-- Safe to run more than once: existing rows are skipped (INSERT IGNORE / NOT EXISTS).
-- Dates are relative to TODAY, so the slots are always in the future.
--
-- Demo logins (password for everyone: 123456)
--   clients:       shira@example.com, maya.k@example.com, liat@example.com
--   professionals: dana@example.com, michal@example.com, yael@example.com, hila@example.com
-- =====================================================================


-- BCrypt hash of the password 123456
SET @pw = '$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222';

-- ---------- 1. categories (skin types / topics) ----------
INSERT IGNORE INTO tip_categories (title, description) VALUES ('עור שומני', 'ברק לאורך היום, נקבוביות בולטות ונטייה לפצעונים');
INSERT IGNORE INTO tip_categories (title, description) VALUES ('עור יבש', 'תחושת מתיחות, קילוף ומראה עמום');
INSERT IGNORE INTO tip_categories (title, description) VALUES ('עור מעורב', 'אזור T שומני ולחיים רגילות או יבשות');
INSERT IGNORE INTO tip_categories (title, description) VALUES ('עור רגיל', 'עור מאוזן, ללא שומניות או יובש בולטים');
INSERT IGNORE INTO tip_categories (title, description) VALUES ('עור רגיש', 'נוטה לאדמומיות, צריבה וגירוי ממוצרים');
INSERT IGNORE INTO tip_categories (title, description) VALUES ('טיפוח שפתיים', 'שפתיים יבשות וסדוקות');

-- ---------- 2. professionals (licensed – they appear in licensed_professionals) ----------
INSERT IGNORE INTO professionals (full_name, specialty, email, password_hash, clinic_location, license_number)
    VALUES ('דנה לוי', 'קוסמטיקאית מוסמכת – עור שומני ואקנה', 'dana@example.com', @pw, 'תל אביב, דיזנגוף 120', 'COS-2019-10452');
INSERT IGNORE INTO professionals (full_name, specialty, email, password_hash, clinic_location, license_number)
    VALUES ('ד"ר מיכל כהן', 'רופאת עור – עור רגיש ויבש', 'michal@example.com', @pw, 'ירושלים, יפו 97', 'MD-2012-33871');
INSERT IGNORE INTO professionals (full_name, specialty, email, password_hash, clinic_location, license_number)
    VALUES ('יעל אברהם', 'קוסמטיקאית פרא-רפואית – טיפולי פנים', 'yael@example.com', @pw, 'חיפה, שדרות מוריה 45', 'PMC-2017-20311');
INSERT IGNORE INTO professionals (full_name, specialty, email, password_hash, clinic_location, license_number)
    VALUES ('הילה מזרחי', 'קוסמטיקאית פרא-רפואית – עור רגיש ורוזציאה', 'hila@example.com', @pw, 'באר שבע, רגר 30', 'PMC-2018-21456');
-- professionals that already existed: add the clinic + license if missing
UPDATE professionals SET clinic_location = 'תל אביב, דיזנגוף 120' WHERE email = 'dana@example.com' AND clinic_location IS NULL;
UPDATE professionals SET license_number = 'COS-2019-10452' WHERE email = 'dana@example.com' AND license_number IS NULL;
UPDATE professionals SET clinic_location = 'ירושלים, יפו 97' WHERE email = 'michal@example.com' AND clinic_location IS NULL;
UPDATE professionals SET license_number = 'MD-2012-33871' WHERE email = 'michal@example.com' AND license_number IS NULL;
UPDATE professionals SET clinic_location = 'חיפה, שדרות מוריה 45' WHERE email = 'yael@example.com' AND clinic_location IS NULL;
UPDATE professionals SET license_number = 'PMC-2017-20311' WHERE email = 'yael@example.com' AND license_number IS NULL;
UPDATE professionals SET clinic_location = 'באר שבע, רגר 30' WHERE email = 'hila@example.com' AND clinic_location IS NULL;
UPDATE professionals SET license_number = 'PMC-2018-21456' WHERE email = 'hila@example.com' AND license_number IS NULL;

-- ---------- 3. clients ----------
INSERT IGNORE INTO users (full_name, email, password_hash, phone) VALUES ('שירה ישראלי', 'shira@example.com', @pw, '050-1234567');
INSERT IGNORE INTO users (full_name, email, password_hash, phone) VALUES ('מאיה כהן', 'maya.k@example.com', @pw, '052-7654321');
INSERT IGNORE INTO users (full_name, email, password_hash, phone) VALUES ('ליאת אזולאי', 'liat@example.com', @pw, '054-1112233');

-- ---------- 4. beauty tips (each one signed by a professional) ----------
INSERT INTO beauty_tips (category_id, professional_id, tip_title, content, recommended_product)
SELECT c.id, p.id, 'ניקוי בוקר וערב', 'שטפי את הפנים פעמיים ביום בג''ל ניקוי ייעודי. הימנעי משפשוף חזק – הוא מגרה את בלוטות השומן.', 'ג''ל ניקוי עם חומצה סליצילית 0.5%'
FROM tip_categories c, professionals p
WHERE c.title = 'עור שומני' AND p.email = 'dana@example.com'
  AND NOT EXISTS (SELECT 1 FROM beauty_tips b WHERE b.tip_title = 'ניקוי בוקר וערב' AND b.professional_id = p.id);
INSERT INTO beauty_tips (category_id, professional_id, tip_title, content, recommended_product)
SELECT c.id, p.id, 'סרום מאזן', '2–3 טיפות אחרי הניקוי. תוצאות בברק נראות תוך כ-4 שבועות.', 'סרום ניאצינאמיד 10%'
FROM tip_categories c, professionals p
WHERE c.title = 'עור שומני' AND p.email = 'dana@example.com'
  AND NOT EXISTS (SELECT 1 FROM beauty_tips b WHERE b.tip_title = 'סרום מאזן' AND b.professional_id = p.id);
INSERT INTO beauty_tips (category_id, professional_id, tip_title, content, recommended_product)
SELECT c.id, p.id, 'הגנה מהשמש', 'SPF 30 לפחות בכל בוקר, גם בימים מעוננים. מרקם מט מתאים במיוחד.', 'קרם הגנה SPF50 מט'
FROM tip_categories c, professionals p
WHERE c.title = 'עור שומני' AND p.email = 'yael@example.com'
  AND NOT EXISTS (SELECT 1 FROM beauty_tips b WHERE b.tip_title = 'הגנה מהשמש' AND b.professional_id = p.id);
INSERT INTO beauty_tips (category_id, professional_id, tip_title, content, recommended_product)
SELECT c.id, p.id, 'ניקוי עדין', 'ניקוי ללא סבון, במים פושרים ולא חמים. מספיק לנקות פעם אחת בערב.', 'חלב ניקוי קרמי'
FROM tip_categories c, professionals p
WHERE c.title = 'עור יבש' AND p.email = 'michal@example.com'
  AND NOT EXISTS (SELECT 1 FROM beauty_tips b WHERE b.tip_title = 'ניקוי עדין' AND b.professional_id = p.id);
INSERT INTO beauty_tips (category_id, professional_id, tip_title, content, recommended_product)
SELECT c.id, p.id, 'לחות עמוקה', 'סרום חומצה היאלורונית על עור לח מעט, ומיד אחריו קרם שינעל את הלחות.', 'סרום חומצה היאלורונית'
FROM tip_categories c, professionals p
WHERE c.title = 'עור יבש' AND p.email = 'michal@example.com'
  AND NOT EXISTS (SELECT 1 FROM beauty_tips b WHERE b.tip_title = 'לחות עמוקה' AND b.professional_id = p.id);
INSERT INTO beauty_tips (category_id, professional_id, tip_title, content, recommended_product)
SELECT c.id, p.id, 'טיפול לפי אזורים', 'סרום מאזן לאזור ה-T ולחות עשירה יותר ללחיים.', 'סרום ניאצינאמיד לאזור ה-T'
FROM tip_categories c, professionals p
WHERE c.title = 'עור מעורב' AND p.email = 'yael@example.com'
  AND NOT EXISTS (SELECT 1 FROM beauty_tips b WHERE b.tip_title = 'טיפול לפי אזורים' AND b.professional_id = p.id);
INSERT INTO beauty_tips (category_id, professional_id, tip_title, content, recommended_product)
SELECT c.id, p.id, 'שגרה בסיסית', 'ניקוי, לחות והגנה – עקביות חשובה יותר מכמות המוצרים.', 'קרם לחות בסיסי'
FROM tip_categories c, professionals p
WHERE c.title = 'עור רגיל' AND p.email = 'yael@example.com'
  AND NOT EXISTS (SELECT 1 FROM beauty_tips b WHERE b.tip_title = 'שגרה בסיסית' AND b.professional_id = p.id);
INSERT INTO beauty_tips (category_id, professional_id, tip_title, content, recommended_product)
SELECT c.id, p.id, 'פחות זה יותר', 'התחילי עם 3 מוצרים בלבד: ניקוי, לחות והגנה, וכולם ללא בישום.', 'קרם לחות ללא בישום'
FROM tip_categories c, professionals p
WHERE c.title = 'עור רגיש' AND p.email = 'hila@example.com'
  AND NOT EXISTS (SELECT 1 FROM beauty_tips b WHERE b.tip_title = 'פחות זה יותר' AND b.professional_id = p.id);
INSERT INTO beauty_tips (category_id, professional_id, tip_title, content, recommended_product)
SELECT c.id, p.id, 'הגנה מינרלית', 'קרם הגנה עם zinc oxide או titanium dioxide פחות מגרה עור רגיש.', 'קרם הגנה מינרלי SPF50'
FROM tip_categories c, professionals p
WHERE c.title = 'עור רגיש' AND p.email = 'michal@example.com'
  AND NOT EXISTS (SELECT 1 FROM beauty_tips b WHERE b.tip_title = 'הגנה מינרלית' AND b.professional_id = p.id);

-- ---------- 5. free slots: next 14 days, Sunday–Thursday only ----------
-- DAYOFWEEK: 1 = Sunday ... 6 = Friday, 7 = Saturday
-- h.m = minutes from midnight (600 = 10:00, 870 = 14:30)
INSERT INTO appointments (professional_id, appointment_time, treatment_type, status, user_id)
SELECT p.id, TIMESTAMPADD(MINUTE, h.m, TIMESTAMPADD(DAY, d.n, CURDATE())), 'טיפול פנים לעור שומני', 'AVAILABLE', NULL
FROM professionals p
CROSS JOIN (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14) d
CROSS JOIN (SELECT 600 AS m UNION ALL SELECT 780 UNION ALL SELECT 960) h
WHERE p.email = 'dana@example.com'
  AND DAYOFWEEK(TIMESTAMPADD(DAY, d.n, CURDATE())) NOT IN (6, 7)
  AND NOT EXISTS (SELECT 1 FROM appointments a
                  WHERE a.professional_id = p.id
                    AND a.appointment_time = TIMESTAMPADD(MINUTE, h.m, TIMESTAMPADD(DAY, d.n, CURDATE())));
INSERT INTO appointments (professional_id, appointment_time, treatment_type, status, user_id)
SELECT p.id, TIMESTAMPADD(MINUTE, h.m, TIMESTAMPADD(DAY, d.n, CURDATE())), 'ייעוץ לעור רגיש', 'AVAILABLE', NULL
FROM professionals p
CROSS JOIN (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14) d
CROSS JOIN (SELECT 540 AS m UNION ALL SELECT 720) h
WHERE p.email = 'michal@example.com'
  AND DAYOFWEEK(TIMESTAMPADD(DAY, d.n, CURDATE())) NOT IN (6, 7)
  AND NOT EXISTS (SELECT 1 FROM appointments a
                  WHERE a.professional_id = p.id
                    AND a.appointment_time = TIMESTAMPADD(MINUTE, h.m, TIMESTAMPADD(DAY, d.n, CURDATE())));
INSERT INTO appointments (professional_id, appointment_time, treatment_type, status, user_id)
SELECT p.id, TIMESTAMPADD(MINUTE, h.m, TIMESTAMPADD(DAY, d.n, CURDATE())), 'טיפול פנים מותאם', 'AVAILABLE', NULL
FROM professionals p
CROSS JOIN (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14) d
CROSS JOIN (SELECT 660 AS m UNION ALL SELECT 900) h
WHERE p.email = 'yael@example.com'
  AND DAYOFWEEK(TIMESTAMPADD(DAY, d.n, CURDATE())) NOT IN (6, 7)
  AND NOT EXISTS (SELECT 1 FROM appointments a
                  WHERE a.professional_id = p.id
                    AND a.appointment_time = TIMESTAMPADD(MINUTE, h.m, TIMESTAMPADD(DAY, d.n, CURDATE())));
INSERT INTO appointments (professional_id, appointment_time, treatment_type, status, user_id)
SELECT p.id, TIMESTAMPADD(MINUTE, h.m, TIMESTAMPADD(DAY, d.n, CURDATE())), 'טיפול מרגיע לרוזציאה', 'AVAILABLE', NULL
FROM professionals p
CROSS JOIN (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14) d
CROSS JOIN (SELECT 630 AS m UNION ALL SELECT 870) h
WHERE p.email = 'hila@example.com'
  AND DAYOFWEEK(TIMESTAMPADD(DAY, d.n, CURDATE())) NOT IN (6, 7)
  AND NOT EXISTS (SELECT 1 FROM appointments a
                  WHERE a.professional_id = p.id
                    AND a.appointment_time = TIMESTAMPADD(MINUTE, h.m, TIMESTAMPADD(DAY, d.n, CURDATE())));

-- ---------- 6. a few booked appointments (so "my appointments" and the calendars are not empty) ----------
SET @shira = (SELECT id FROM users WHERE email = 'shira@example.com');
SET @maya = (SELECT id FROM users WHERE email = 'maya.k@example.com');
SET @liat = (SELECT id FROM users WHERE email = 'liat@example.com');
SET @dana = (SELECT id FROM professionals WHERE email = 'dana@example.com');
SET @michal = (SELECT id FROM professionals WHERE email = 'michal@example.com');
SET @yael = (SELECT id FROM professionals WHERE email = 'yael@example.com');
SET @hila = (SELECT id FROM professionals WHERE email = 'hila@example.com');

-- each block books the earliest free future slot of that professional for that client,
-- only if she does not already have a future appointment with that professional (safe to run again)
SET @has = (SELECT COUNT(*) FROM appointments WHERE user_id = @shira AND professional_id = @dana AND appointment_time > NOW());
UPDATE appointments SET status = 'BOOKED', user_id = @shira
WHERE professional_id = @dana AND status = 'AVAILABLE' AND appointment_time > NOW() AND @has = 0
ORDER BY appointment_time LIMIT 1;

SET @has = (SELECT COUNT(*) FROM appointments WHERE user_id = @shira AND professional_id = @michal AND appointment_time > NOW());
UPDATE appointments SET status = 'BOOKED', user_id = @shira
WHERE professional_id = @michal AND status = 'AVAILABLE' AND appointment_time > NOW() AND @has = 0
ORDER BY appointment_time LIMIT 1;

SET @has = (SELECT COUNT(*) FROM appointments WHERE user_id = @maya AND professional_id = @dana AND appointment_time > NOW());
UPDATE appointments SET status = 'BOOKED', user_id = @maya
WHERE professional_id = @dana AND status = 'AVAILABLE' AND appointment_time > NOW() AND @has = 0
ORDER BY appointment_time LIMIT 1;

SET @has = (SELECT COUNT(*) FROM appointments WHERE user_id = @liat AND professional_id = @hila AND appointment_time > NOW());
UPDATE appointments SET status = 'BOOKED', user_id = @liat
WHERE professional_id = @hila AND status = 'AVAILABLE' AND appointment_time > NOW() AND @has = 0
ORDER BY appointment_time LIMIT 1;

-- a past appointment of Shira, one week ago on a weekday (shows as "עבר" and cannot be cancelled)
SET @past = TIMESTAMPADD(MINUTE, 660, TIMESTAMPADD(DAY,
            -7 - (CASE DAYOFWEEK(CURDATE()) WHEN 6 THEN 1 WHEN 7 THEN 2 ELSE 0 END), CURDATE()));
SET @has = (SELECT COUNT(*) FROM appointments WHERE professional_id = @yael AND appointment_time = @past);
INSERT INTO appointments (professional_id, appointment_time, treatment_type, status, user_id)
SELECT @yael, @past, 'טיפול פנים מותאם', 'BOOKED', @shira FROM DUAL WHERE @has = 0;

-- ---------- 7. check ----------
SELECT p.full_name, p.clinic_location,
       SUM(a.status = 'AVAILABLE' AND a.appointment_time > NOW()) AS free_future_slots,
       SUM(a.status = 'BOOKED') AS booked
FROM professionals p
LEFT JOIN appointments a ON a.professional_id = p.id
GROUP BY p.id, p.full_name, p.clinic_location;
