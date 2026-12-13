-- MySQL dump 10.13  Distrib 8.0.44, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: beauty_app
-- ------------------------------------------------------
-- Server version	8.0.44

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `appointments`
--

DROP TABLE IF EXISTS `appointments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `appointments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `professional_id` int NOT NULL,
  `appointment_time` datetime NOT NULL,
  `treatment_type` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('AVAILABLE','BOOKED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'AVAILABLE',
  `user_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_appointments_professional` (`professional_id`),
  KEY `fk_appointments_user` (`user_id`),
  CONSTRAINT `fk_appointments_professional` FOREIGN KEY (`professional_id`) REFERENCES `professionals` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_appointments_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=195 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `appointments`
--

LOCK TABLES `appointments` WRITE;
/*!40000 ALTER TABLE `appointments` DISABLE KEYS */;
INSERT INTO `appointments` VALUES (1,1,'2026-12-07 10:00:00','אבחון עור וניקוי פנים ראשוני','AVAILABLE',NULL),(2,1,'2026-12-07 11:30:00','התאמת שגרת טיפוח לעור שומני','AVAILABLE',NULL),(3,2,'2026-12-07 16:00:00','טיפול לחות והרגעה לעור יבש','AVAILABLE',NULL),(4,3,'2026-12-07 09:30:00','עיצוב וסידור גבות טבעי','AVAILABLE',NULL),(5,1,'2026-11-25 13:00:00','טיפול פנים מאזן','BOOKED',1),(6,2,'2026-12-07 12:00:00','ייעוץ טיפוח למתחילות','AVAILABLE',NULL),(7,3,'2026-12-01 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(8,3,'2026-12-01 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(9,2,'2026-12-01 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(10,2,'2026-12-01 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(11,1,'2026-12-01 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(12,1,'2026-12-01 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(13,3,'2026-12-02 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(14,3,'2026-12-02 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(15,2,'2026-12-02 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(16,2,'2026-12-02 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(17,1,'2026-12-02 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(18,1,'2026-12-02 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(19,3,'2026-12-03 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(20,3,'2026-12-03 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(21,2,'2026-12-03 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(22,2,'2026-12-03 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(23,1,'2026-12-03 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(24,1,'2026-12-03 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(25,3,'2026-12-06 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(26,3,'2026-12-06 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(27,2,'2026-12-06 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(28,2,'2026-12-06 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(29,1,'2026-12-06 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(30,1,'2026-12-06 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(31,3,'2026-12-07 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(32,3,'2026-12-07 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(33,2,'2026-12-07 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(34,2,'2026-12-07 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(35,1,'2026-12-07 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(36,3,'2026-12-08 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(37,3,'2026-12-08 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(38,2,'2026-12-08 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(39,2,'2026-12-08 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(40,1,'2026-12-08 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(41,1,'2026-12-08 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(42,3,'2026-12-09 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(43,3,'2026-12-09 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(44,2,'2026-12-09 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(45,2,'2026-12-09 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(46,1,'2026-12-09 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(47,1,'2026-12-09 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(48,3,'2026-12-10 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(49,3,'2026-12-10 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(50,2,'2026-12-10 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(51,2,'2026-12-10 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(52,1,'2026-12-10 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(53,1,'2026-12-10 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(54,3,'2026-12-13 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(55,3,'2026-12-13 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(56,2,'2026-12-13 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(57,2,'2026-12-13 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(58,1,'2026-12-13 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(59,1,'2026-12-13 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(60,3,'2026-12-14 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(61,3,'2026-12-14 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(62,2,'2026-12-14 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(63,2,'2026-12-14 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(64,1,'2026-12-14 10:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(65,1,'2026-12-14 14:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(70,4,'2026-12-01 16:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(71,4,'2026-12-01 13:00:00','טיפול פנים לעור שומני','BOOKED',6),(72,4,'2026-12-01 10:00:00','טיפול פנים לעור שומני','BOOKED',5),(73,4,'2026-12-02 16:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(74,4,'2026-12-02 13:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(75,4,'2026-12-02 10:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(76,4,'2026-12-03 16:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(77,4,'2026-12-03 13:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(78,4,'2026-12-03 10:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(79,4,'2026-12-06 16:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(80,4,'2026-12-06 13:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(81,4,'2026-12-06 10:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(82,4,'2026-12-07 16:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(83,4,'2026-12-07 13:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(84,4,'2026-12-07 10:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(85,4,'2026-12-08 16:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(86,4,'2026-12-08 13:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(87,4,'2026-12-08 10:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(88,4,'2026-12-09 16:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(89,4,'2026-12-09 13:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(90,4,'2026-12-09 10:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(91,4,'2026-12-10 16:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(92,4,'2026-12-10 13:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(93,4,'2026-12-10 10:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(94,4,'2026-12-13 16:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(95,4,'2026-12-13 13:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(96,4,'2026-12-13 10:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(97,4,'2026-12-14 16:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(98,4,'2026-12-14 13:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(99,4,'2026-12-14 10:00:00','טיפול פנים לעור שומני','AVAILABLE',NULL),(101,5,'2026-12-01 12:00:00','ייעוץ לעור רגיש','BOOKED',8),(102,5,'2026-12-01 09:00:00','ייעוץ לעור רגיש','BOOKED',5),(103,5,'2026-12-02 12:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(105,5,'2026-12-03 12:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(106,5,'2026-12-03 09:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(107,5,'2026-12-06 12:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(108,5,'2026-12-06 09:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(109,5,'2026-12-07 12:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(110,5,'2026-12-07 09:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(111,5,'2026-12-08 12:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(112,5,'2026-12-08 09:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(113,5,'2026-12-09 12:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(114,5,'2026-12-09 09:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(115,5,'2026-12-10 12:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(116,5,'2026-12-10 09:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(117,5,'2026-12-13 12:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(118,5,'2026-12-13 09:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(119,5,'2026-12-14 12:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(120,5,'2026-12-14 09:00:00','ייעוץ לעור רגיש','AVAILABLE',NULL),(132,6,'2026-12-01 15:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(133,6,'2026-12-01 11:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(134,6,'2026-12-02 15:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(135,6,'2026-12-02 11:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(136,6,'2026-12-03 15:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(137,6,'2026-12-03 11:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(138,6,'2026-12-06 15:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(139,6,'2026-12-06 11:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(140,6,'2026-12-07 15:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(141,6,'2026-12-07 11:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(142,6,'2026-12-08 15:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(143,6,'2026-12-08 11:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(144,6,'2026-12-09 15:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(145,6,'2026-12-09 11:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(146,6,'2026-12-10 15:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(147,6,'2026-12-10 11:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(148,6,'2026-12-13 15:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(149,6,'2026-12-13 11:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(150,6,'2026-12-14 15:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(151,6,'2026-12-14 11:00:00','טיפול פנים מותאם','AVAILABLE',NULL),(163,7,'2026-12-01 14:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(164,7,'2026-12-01 10:30:00','טיפול מרגיע לרוזציאה','BOOKED',7),(165,7,'2026-12-02 14:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(166,7,'2026-12-02 10:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(167,7,'2026-12-03 14:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(168,7,'2026-12-03 10:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(169,7,'2026-12-06 14:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(170,7,'2026-12-06 10:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(171,7,'2026-12-07 14:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(172,7,'2026-12-07 10:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(173,7,'2026-12-08 14:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(174,7,'2026-12-08 10:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(175,7,'2026-12-09 14:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(176,7,'2026-12-09 10:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(177,7,'2026-12-10 14:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(178,7,'2026-12-10 10:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(179,7,'2026-12-13 14:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(180,7,'2026-12-13 10:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(181,7,'2026-12-14 14:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(182,7,'2026-12-14 10:30:00','טיפול מרגיע לרוזציאה','AVAILABLE',NULL),(194,6,'2026-11-23 11:00:00','טיפול פנים מותאם','BOOKED',5);
/*!40000 ALTER TABLE `appointments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `beauty_tips`
--

DROP TABLE IF EXISTS `beauty_tips`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `beauty_tips` (
  `id` int NOT NULL AUTO_INCREMENT,
  `category_id` int NOT NULL,
  `professional_id` int NOT NULL,
  `tip_title` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `recommended_product` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_tips_category` (`category_id`),
  KEY `fk_tips_professional` (`professional_id`),
  CONSTRAINT `fk_tips_category` FOREIGN KEY (`category_id`) REFERENCES `tip_categories` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_tips_professional` FOREIGN KEY (`professional_id`) REFERENCES `professionals` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `beauty_tips`
--

LOCK TABLES `beauty_tips` WRITE;
/*!40000 ALTER TABLE `beauty_tips` DISABLE KEYS */;
INSERT INTO `beauty_tips` VALUES (1,1,1,'אל תדלגי על קרם לחות גם כשהעור מבריק','שטיפת יתר או ויתור על לחות גורמים לעור השומני לייצר עוד שומן כפיצוי. בחרי ג׳ל לחות קליל נטול שומן (Oil-Free) בבוקר ובערב.','ג׳ל לחות קליל לעור שומני (Oil-Free)'),(2,1,1,'ניקוי עדין פעמיים ביום','השתמשי בתכשיר ניקוי מאזן שלא משאיר תחושת מתיחות או צריבה, ושטפי במים פושרים ולא חמים.','תכשיר ניקוי מאזן לעור שומני'),(3,2,2,'בניית מחסום לחות לפני חומצות פעילות','אם את מתחילה בטיפוח, התמקדי קודם בניקוי עדין, קרם לחות עשיר ומקדם הגנה לפני שמכניסים חומרים פעילים.','קרם לחות מזין למחסום העור'),(4,3,3,'הכלל הפשוט של 3 שלבים בבוקר','ניקוי או שטיפה במים -> קרם לחות שמתאים לסוג העור -> מקדם הגנה SPF. לא צריך 10 מוצרים כדי להתחיל.','מקדם הגנה יומיומי SPF 50'),(5,1,4,'ניקוי בוקר וערב','שטפי את הפנים פעמיים ביום בג\'ל ניקוי ייעודי. הימנעי משפשוף חזק – הוא מגרה את בלוטות השומן.','ג\'ל ניקוי עם חומצה סליצילית 0.5%'),(6,4,4,'ניקוי בוקר וערב','שטפי את הפנים פעמיים ביום בג\'ל ניקוי ייעודי. הימנעי משפשוף חזק – הוא מגרה את בלוטות השומן.','ג\'ל ניקוי עם חומצה סליצילית 0.5%'),(8,1,4,'סרום מאזן','2–3 טיפות אחרי הניקוי. תוצאות בברק נראות תוך כ-4 שבועות.','סרום ניאצינאמיד 10%'),(9,4,4,'סרום מאזן','2–3 טיפות אחרי הניקוי. תוצאות בברק נראות תוך כ-4 שבועות.','סרום ניאצינאמיד 10%'),(11,1,6,'הגנה מהשמש','SPF 30 לפחות בכל בוקר, גם בימים מעוננים. מרקם מט מתאים במיוחד.','קרם הגנה SPF50 מט'),(12,4,6,'הגנה מהשמש','SPF 30 לפחות בכל בוקר, גם בימים מעוננים. מרקם מט מתאים במיוחד.','קרם הגנה SPF50 מט'),(14,5,5,'ניקוי עדין','ניקוי ללא סבון, במים פושרים ולא חמים. מספיק לנקות פעם אחת בערב.','חלב ניקוי קרמי'),(15,5,5,'לחות עמוקה','סרום חומצה היאלורונית על עור לח מעט, ומיד אחריו קרם שינעל את הלחות.','סרום חומצה היאלורונית'),(16,6,6,'טיפול לפי אזורים','סרום מאזן לאזור ה-T ולחות עשירה יותר ללחיים.','סרום ניאצינאמיד לאזור ה-T'),(17,7,6,'שגרה בסיסית','ניקוי, לחות והגנה – עקביות חשובה יותר מכמות המוצרים.','קרם לחות בסיסי'),(18,8,7,'פחות זה יותר','התחילי עם 3 מוצרים בלבד: ניקוי, לחות והגנה, וכולם ללא בישום.','קרם לחות ללא בישום'),(19,8,5,'הגנה מינרלית','קרם הגנה עם zinc oxide או titanium dioxide פחות מגרה עור רגיש.','קרם הגנה מינרלי SPF50');
/*!40000 ALTER TABLE `beauty_tips` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `licensed_professionals`
--

DROP TABLE IF EXISTS `licensed_professionals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `licensed_professionals` (
  `id` int NOT NULL AUTO_INCREMENT,
  `license_number` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `full_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `specialty` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `clinic_city` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issued_by` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `valid_until` date NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_licensed_license` (`license_number`)
) ENGINE=InnoDB AUTO_INCREMENT=151 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `licensed_professionals`
--

LOCK TABLES `licensed_professionals` WRITE;
/*!40000 ALTER TABLE `licensed_professionals` DISABLE KEYS */;
INSERT INTO `licensed_professionals` VALUES (1,'COS-2019-10452','דנה לוי','קוסמטיקאית מוסמכת – עור שומני ואקנה','תל אביב','רשות ההסמכה לקוסמטיקה','2028-12-31'),(2,'MD-2012-33871','ד\"ר מיכל כהן','רופאת עור – עור רגיש ויבש','ירושלים','משרד הבריאות','2030-06-30'),(3,'PMC-2017-20311','יעל אברהם','קוסמטיקאית פרא-רפואית – טיפולי פנים','חיפה','רשות ההסמכה לקוסמטיקה','2027-09-30'),(4,'COS-2020-11873','נועה פרידמן','קוסמטיקאית – טיפולי אנטי-אייג\'ינג','רמת גן','רשות ההסמכה לקוסמטיקה','2029-03-31'),(5,'MD-2015-35102','ד\"ר רונית שפירא','רופאת עור – אקנה ופיגמנטציה','פתח תקווה','משרד הבריאות','2031-01-31'),(6,'PMC-2018-21456','הילה מזרחי','קוסמטיקאית פרא-רפואית – עור רגיש ורוזציאה','באר שבע','רשות ההסמכה לקוסמטיקה','2028-05-31'),(7,'COS-2021-12690','מאיה גולן','קוסמטיקאית – טיפוח עור לנערות','ראשון לציון','רשות ההסמכה לקוסמטיקה','2029-11-30'),(8,'COS-2016-09877','שני ביטון','קוסמטיקאית – פילינג וניקוי עמוק','נתניה','רשות ההסמכה לקוסמטיקה','2027-07-31'),(9,'COS-2010-05521','אורית דהן','קוסמטיקאית – טיפולי פנים','חולון','רשות ההסמכה לקוסמטיקה','2023-12-31'),(10,'MD-2008-29004','ד\"ר אבי כץ','רופא עור – כללי','הרצליה','משרד הבריאות','2024-06-30'),(11,'COS-2009-36911','תמר שלום','קוסמטיקאית – עור שומני ואקנה','ירושלים','רשות ההסמכה לקוסמטיקה','2029-03-30'),(12,'MD-2015-12972','ד\"ר דנית מזרחי','רופאת עור – ילדים ונוער','באר שבע','משרד הבריאות','2030-03-30'),(13,'COS-2020-17244','טל לוי','קוסמטיקאית מוסמכת – טיפולי פנים','בת ים','רשות ההסמכה לקוסמטיקה','2031-06-30'),(14,'MD-2017-28358','ד\"ר רחל קדוש','רופאת עור – אקנה','ראשון לציון','משרד הבריאות','2027-06-30'),(15,'PMC-2009-16748','ליאת קדוש','קוסמטיקאית – טיפוח לנערות','הרצליה','רשות ההסמכה לקוסמטיקה','2032-12-30'),(16,'COS-2017-36030','רוני גבאי','קוסמטיקאית – עור יבש','נצרת','רשות ההסמכה לקוסמטיקה','2032-06-30'),(17,'PMC-2018-24707','יערה גרינברג','קוסמטיקאית – טיפולי אנטי-אייג\'ינג','מודיעין','רשות ההסמכה לקוסמטיקה','2031-03-30'),(18,'COS-2012-23818','ליה חדד','קוסמטיקאית מוסמכת – טיפולי פנים','רמת גן','רשות ההסמכה לקוסמטיקה','2032-03-30'),(19,'COS-2022-37524','מיכל אוחיון','קוסמטיקאית – עור שומני ואקנה','ירושלים','רשות ההסמכה לקוסמטיקה','2029-12-30'),(20,'COS-2022-33482','סיון ברק','קוסמטיקאית פרא-רפואית – טיפולי פילינג','הרצליה','רשות ההסמכה לקוסמטיקה','2032-09-30'),(21,'COS-2023-17150','מיכל פרץ','קוסמטיקאית – טיפולי אנטי-אייג\'ינג','אשקלון','רשות ההסמכה לקוסמטיקה','2028-06-30'),(22,'COS-2013-23161','יערה מזרחי','קוסמטיקאית – טיפולי אנטי-אייג\'ינג','קריית שמונה','רשות ההסמכה לקוסמטיקה','2028-12-30'),(23,'COS-2020-14945','לירון רוזן','קוסמטיקאית – עור שומני ואקנה','עפולה','רשות ההסמכה לקוסמטיקה','2028-06-30'),(24,'MD-2013-18609','ד\"ר יערה אשכנזי','רופאת עור – עור רגיש ורוזציאה','רעננה','משרד הבריאות','2027-06-30'),(25,'PMC-2012-38154','טל חדד','קוסמטיקאית מוסמכת – טיפולי פנים','אשקלון','רשות ההסמכה לקוסמטיקה','2030-12-31'),(26,'COS-2020-16245','יערה ברק','קוסמטיקאית – עור שומני ואקנה','ראשון לציון','רשות ההסמכה לקוסמטיקה','2028-12-30'),(27,'PMC-2008-14956','אלה פרץ','קוסמטיקאית – עור שומני ואקנה','נתניה','רשות ההסמכה לקוסמטיקה','2029-03-30'),(28,'COS-2016-29735','תמר ברק','קוסמטיקאית – עור רגיש','כפר סבא','רשות ההסמכה לקוסמטיקה','2030-03-30'),(29,'COS-2023-12814','רוני אוחיון','קוסמטיקאית – עור יבש','כפר סבא','רשות ההסמכה לקוסמטיקה','2027-09-30'),(30,'COS-2008-27309','שירן סויסה','קוסמטיקאית – עור רגיש','אילת','רשות ההסמכה לקוסמטיקה','2028-03-30'),(31,'PMC-2016-22016','אפרת וקנין','קוסמטיקאית – עור יבש','אילת','רשות ההסמכה לקוסמטיקה','2029-06-30'),(32,'MD-2014-36413','ד\"ר איילת זילברמן','רופאת עור – אקנה','מודיעין','משרד הבריאות','2030-06-30'),(33,'COS-2008-25474','נגה כהן','קוסמטיקאית – טיפולי אנטי-אייג\'ינג','הוד השרון','רשות ההסמכה לקוסמטיקה','2028-09-30'),(34,'COS-2015-17433','לירון מזרחי','קוסמטיקאית – טיפוח לנערות','כפר סבא','רשות ההסמכה לקוסמטיקה','2028-09-30'),(35,'COS-2008-39792','חן אלון','קוסמטיקאית – עור רגיש','אשקלון','רשות ההסמכה לקוסמטיקה','2032-03-30'),(36,'COS-2023-24218','ליה אברהם','קוסמטיקאית – עור רגיש','אשקלון','רשות ההסמכה לקוסמטיקה','2027-12-31'),(37,'COS-2013-14162','ליאת נחום','קוסמטיקאית מוסמכת – טיפולי פנים','טבריה','רשות ההסמכה לקוסמטיקה','2028-12-30'),(38,'COS-2019-27978','יערה רוזן','קוסמטיקאית – עור יבש','מודיעין','רשות ההסמכה לקוסמטיקה','2027-03-30'),(39,'COS-2014-10917','תמר יוסף','קוסמטיקאית – טיפולי אנטי-אייג\'ינג','נצרת','רשות ההסמכה לקוסמטיקה','2028-09-30'),(40,'COS-2012-39819','סהר יוסף','קוסמטיקאית – עור רגיש','רעננה','רשות ההסמכה לקוסמטיקה','2030-12-30'),(41,'MD-2022-35444','ד\"ר אנה כהן','רופאת עור – אקנה','אשדוד','משרד הבריאות','2031-03-30'),(42,'MD-2011-28234','ד\"ר מיכל נחום','רופאת עור – כללי','רעננה','משרד הבריאות','2029-12-30'),(43,'MD-2009-35305','ד\"ר עדי אזולאי','רופאת עור – כללי','חיפה','משרד הבריאות','2031-12-30'),(44,'PMC-2014-19082','מיכל סויסה','קוסמטיקאית – טיפוח לנערות','קריית שמונה','רשות ההסמכה לקוסמטיקה','2031-12-30'),(45,'PMC-2016-39253','חן שטרן','קוסמטיקאית פרא-רפואית – צלקות ופיגמנטציה','ראשון לציון','רשות ההסמכה לקוסמטיקה','2030-06-30'),(46,'COS-2015-12396','קרן מזרחי','קוסמטיקאית פרא-רפואית – צלקות ופיגמנטציה','פתח תקווה','רשות ההסמכה לקוסמטיקה','2032-09-30'),(47,'COS-2019-18293','הדס רוזן','קוסמטיקאית – עור יבש','אשקלון','רשות ההסמכה לקוסמטיקה','2030-06-30'),(48,'COS-2015-33144','שירן רוזן','קוסמטיקאית פרא-רפואית – טיפולי פילינג','בת ים','רשות ההסמכה לקוסמטיקה','2031-12-30'),(49,'MD-2019-10638','ד\"ר קרן מזרחי','רופאת עור – עור רגיש ורוזציאה','קריית שמונה','משרד הבריאות','2031-12-31'),(50,'MD-2017-26785','ד\"ר קרן סויסה','רופאת עור – כללי','חיפה','משרד הבריאות','2027-06-30');
/*!40000 ALTER TABLE `licensed_professionals` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `professionals`
--

DROP TABLE IF EXISTS `professionals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `professionals` (
  `id` int NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `specialty` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `clinic_location` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `license_number` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_professionals_email` (`email`),
  UNIQUE KEY `uq_professionals_license` (`license_number`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `professionals`
--

LOCK TABLES `professionals` WRITE;
/*!40000 ALTER TABLE `professionals` DISABLE KEYS */;
INSERT INTO `professionals` VALUES (1,'רוני מזרחי','קוסמטיקאית רפואית וטיפול בעור שומני/אקנה','pro1@example.com','$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222',NULL,NULL),(2,'דנה ברק','מומחית טיפוח, לחות ושיקום מחסום העור','pro2@example.com','$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222',NULL,NULL),(3,'שיר אלון','עיצוב גבות וטיפולי פנים משלימים','pro3@example.com','$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222',NULL,NULL),(4,'דנה לוי','קוסמטיקאית מוסמכת – עור שומני ואקנה','dana@example.com','$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222','תל אביב, דיזנגוף 120','COS-2019-10452'),(5,'ד\"ר מיכל כהן','רופאת עור – עור רגיש ויבש','michal@example.com','$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222','ירושלים, יפו 97','MD-2012-33871'),(6,'יעל אברהם','קוסמטיקאית פרא-רפואית – טיפולי פנים','yael@example.com','$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222','חיפה, שדרות מוריה 45','PMC-2017-20311'),(7,'הילה מזרחי','קוסמטיקאית פרא-רפואית – עור רגיש ורוזציאה','hila@example.com','$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222','באר שבע, רגר 30','PMC-2018-21456');
/*!40000 ALTER TABLE `professionals` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tip_categories`
--

DROP TABLE IF EXISTS `tip_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tip_categories` (
  `id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tip_categories`
--

LOCK TABLES `tip_categories` WRITE;
/*!40000 ALTER TABLE `tip_categories` DISABLE KEYS */;
INSERT INTO `tip_categories` VALUES (1,'עור שומני','טיפים לאיזון הפרשת שומן, מניעת ברק וניקוי עדין בלי לייבש'),(2,'עור יבש ורגיש','שגרות הזנה, לחות והרגעת אדמומיות למתחילות'),(3,'שגרת טיפוח למתחילות','איך לבנות שגרה פשוטה של בוקר וערב בלי להתבלבל'),(4,'עור שומני','ברק לאורך היום, נקבוביות בולטות ונטייה לפצעונים'),(5,'עור יבש','תחושת מתיחות, קילוף ומראה עמום'),(6,'עור מעורב','אזור T שומני ולחיים רגילות או יבשות'),(7,'עור רגיל','עור מאוזן, ללא שומניות או יובש בולטים'),(8,'עור רגיש','נוטה לאדמומיות, צריבה וגירוי ממוצרים'),(9,'טיפוח שפתיים','שפתיים יבשות וסדוקות');
/*!40000 ALTER TABLE `tip_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'נועה כהן','noa.cohen@example.com','$2a$10$examplehashnoacohen1234567890123456789012','050-1234567','2026-11-22 12:46:02'),(2,'מאיה לוי','maya.levi@example.com','$2a$10$examplehashmayalevi1234567890123456789012','052-7654321','2026-11-22 12:46:02'),(3,'תמר אברהם','tamar.avraham@example.com','$2a$10$examplehashtamaravraham123456789012345678','054-9876543','2026-11-22 12:46:02'),(4,'נגה','noga@gmail.com','$2a$10$CJMsILo/RBckx2HDcaCc9O5MyGBe1pgxa.s29eUdd2eHom1qbkzlW','0533400738','2026-11-30 11:55:34'),(5,'שירה ישראלי','shira@example.com','$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222','050-1234567','2026-11-30 12:16:24'),(6,'מאיה כהן','maya.k@example.com','$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222','052-7654321','2026-11-30 12:16:24'),(7,'ליאת אזולאי','liat@example.com','$2a$10$OWLfCgdDVVHwS2feZeaIiudZfKmVm21EMYW1n9JNkIdy0W7uCL222','054-1112233','2026-11-30 12:16:24'),(8,'ניה','noganoga@gmail.com','$2a$10$JiEsc6F6hwQvPM3p3lkibO4MuYb/F2c786fzpoVE7hmwrW8o3UzCG','0533400738','2026-11-30 12:19:27');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-13 15:07:33
