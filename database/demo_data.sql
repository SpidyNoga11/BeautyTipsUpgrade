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

USE beauty_app;   -- change to the name of your database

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
