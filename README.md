# העור שלי – מערכת לניהול תורים ועצות ביוטי

המערכת נותנת לנשים ולנערות שרוצות להתחיל לטפח את עצמן, ולא יודעות מאיפה להתחיל, מקום אחד שבו הן:
1. **בוחרות סוג עור או נושא** (למשל עור שומני) ורואות **עצות ברורות והמלצות למוצרים**. בתחתית כל המלצה מופיעים **שם איש/ת המקצוע שהמליץ/ה ותחום ההתמחות**.
2. **רואות תורים פנויים** לפי סוג טיפול ואיש/ת מקצוע, ו**משריינות תור** מיד, בלי לחכות למענה טלפוני.
3. **מבטלות תור עתידי** שקבעו.

אנשי מקצוע **נרשמים** (רק בעלי רישיון בתוקף שמופיעים במאגר המורשים) עם **מיקום הקליניקה**, ומתחברים ל**אזור איש המקצוע**, ושם הם מוסיפים חלונות זמן פנויים ליומן, מפרסמים עצות והמלצות מוצרים תחת שמם, ורואים את התורים שנקבעו להם.

## 📄 תיעוד הפרויקט
**[דף התיעוד המלא](https://claude.ai/artifact/TzbLMcfHdWRMYTrmMETu9Y)**: תרשים ישויות (ERD), רשימת נקודות קצה, טבלת הרשאות, סקריפט מסד נתונים עם Mock Data וטבלת עקיבות.
אותו דף נמצא גם בריפו, בקובץ [`docs/index.html`](docs/index.html). מורידים אותו ופותחים בדפדפן.

## טכנולוגיות
Java 21 · Spring Boot 3.5 · Spring Data JPA · **MySQL 8** · BCrypt לסיסמאות · Bean Validation · HTML/JS (ממשק בעברית)

## מסד הנתונים (לפי תרשים ה-ERD)
| טבלה | עמודות | קשרים |
|---|---|---|
| `users` | id, full_name, email (ייחודי), password_hash, phone, created_at | – |
| `professionals` | id, full_name, specialty, email (ייחודי), password_hash, clinic_location, license_number (ייחודי) | – |
| `licensed_professionals` | id, license_number (ייחודי), full_name, specialty, clinic_city, issued_by, valid_until | מאגר המורשים (נתוני דוגמה ב-`data.sql`) |
| `tip_categories` | id, title (ייחודי), description | – |
| `beauty_tips` | id, category_id, professional_id, tip_title, content, recommended_product | ← tip_categories, ← professionals |
| `appointments` | id, professional_id, appointment_time, treatment_type, status ENUM, user_id | ← professionals, ← users |

- **`appointments` = חלונות זמן.** איש המקצוע מוסיף חלון בסטטוס `AVAILABLE` (בלי `user_id`). כשלקוחה משריינת, הסטטוס הופך ל-`BOOKED` ו-`user_id` מקבל את ה-id שלה. כשהיא מבטלת, התור חוזר להיות `AVAILABLE`.
- **מקור אחד לטבלאות:** ההגדרה נמצאת רק ב-`src/main/resources/schema.sql`.
  - האפליקציה מריצה את הקובץ בכל עלייה (`spring.sql.init.mode=always`).
  - בזכות `CREATE TABLE IF NOT EXISTS`, טבלאות קיימות לא נוצרות מחדש והנתונים לא נמחקים.
  - Hibernate לא יוצר ולא משנה טבלאות (`ddl-auto=none`).
- **מסד קיים מהגרסה הקודמת:** מריצים פעם אחת ב-MySQL Workbench, לפי הסדר:
  1. `database/migration_to_requirements.sql`: אימייל וסיסמה לאנשי מקצוע, ו-`status` עם הערכים `AVAILABLE`/`BOOKED`.
  2. `database/migration_2_clinic_and_license.sql`: מיקום קליניקה ומספר רישיון.
- **נתוני דוגמה להדגמת התורים:** `database/demo_data.sql`. הסקריפט מכניס אנשי מקצוע עם קליניקה, לקוחות, עצות, חלונות פנויים לשבועיים הקרובים (א'–ה') וכמה תורים שנקבעו. אפשר להריץ אותו שוב, והוא לא יוצר כפילויות.
- **מאגר המורשים:** הטבלה `licensed_professionals` נוצרת ומתמלאת אוטומטית בכל הפעלה (`schema.sql` + `data.sql`, עם `INSERT IGNORE`).
- **`database/skincare_db.sql` הוא סקריפט מלא אחד ל-MySQL Workbench.** הוא יוצר את מסד הנתונים `beauty_app`, בונה את כל הטבלאות וממלא את מאגר המורשים ואת נתוני הדוגמה. אפשר להריץ אותו שוב ושוב: הוא לא מוחק נתונים ולא יוצר כפילויות.
- **סיסמאות:** של לקוחות ושל אנשי מקצוע נשמרות רק כ-hash של BCrypt, וה-hash לא נשלח אף פעם ב-API.

## הרצה
לא צריך להתקין Maven, כי הפרויקט כולל את Maven Wrapper. צריך רק Java 21.
הפקודות כתובות ל-Windows (PowerShell). ב-Mac/Linux כותבים `./mvnw` במקום `.\mvnw.cmd`.

### 1. בלי MySQL (הכי מהיר לבדיקה)
מסד נתונים זמני בזיכרון, עם נתוני דוגמה שנטענים אוטומטית:
```powershell
.\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=h2"
```

### 2. עם MySQL
1. צריך שרת MySQL פעיל על `localhost:3306`.
2. מומלץ: מריצים ב-MySQL Workbench את `database/skincare_db.sql`. הסקריפט יוצר את מסד הנתונים `beauty_app` עם כל הטבלאות ונתוני הדוגמה.
3. מגדירים שם משתמש וסיסמה של MySQL, ומריצים:
```powershell
$env:DB_USERNAME="root"
$env:DB_PASSWORD="הסיסמה_שלך"
.\mvnw.cmd spring-boot:run
```
אפשר גם לכתוב אותם ישירות ב-`src/main/resources/application.properties`.

### כניסה לאפליקציה
פותחים בדפדפן: **http://localhost:8080** (הסיסמה של כל משתמשי הדוגמה: `123456`)
- לקוחה: `shira@example.com`
- אנשי מקצוע: `dana@example.com`, `michal@example.com`, `yael@example.com`
- אחרי הרצת `database/skincare_db.sql` יש גם את הלקוחות `maya.k@example.com` ו-`liat@example.com`, ואת איש המקצוע `hila@example.com`.

### בדיקות
```powershell
.\mvnw.cmd test
```
הבדיקות רצות על H2 במצב תאימות ל-MySQL, ולכן לא צריך שרת MySQL כדי להריץ אותן. כל בדיקה ממופה לדרישה במסמך הדרישות.

## מבנה הפרויקט
```
src/main/java/com/college/skincare
├── model/        ישויות: User, Professional, TipCategory, BeautyTip, Appointment
├── repository/   ממשקי Spring Data JPA (כל השאילתות כ-Prepared Statement)
├── service/      הלוגיקה העסקית והכללים
├── controller/   REST API + SessionUser (התחברות והרשאות)
├── dto/          אובייקטי בקשה ותשובה עם ולידציה
├── exception/    טיפול אחיד בשגיאות (400/401/403/404/409)
└── config/       PasswordConfig (BCrypt), DataSeeder (נתוני דוגמה, רק כשמסד הנתונים ריק)
src/main/resources/schema.sql          הגדרת הטבלאות
src/main/resources/static/index.html   ממשק המשתמש
src/main/resources/data.sql            מאגר אנשי המקצוע המורשים (נתוני דוגמה)
database/migration_to_requirements.sql עדכון מסד קיים (1)
database/migration_2_clinic_and_license.sql עדכון מסד קיים (2)
database/demo_data.sql                 נתוני דוגמה להדגמה
database/skincare_db.sql               סקריפט מלא: מסד נתונים + טבלאות + נתוני דמה
docs/index.html                        דף התיעוד (ERD, נקודות קצה, הרשאות, סקריפט, עקיבות)
```

## הרשמת איש מקצוע ואימות רישיון
1. איש המקצוע ממלא: שם מלא (כמו ברישיון), מספר רישיון, מיקום הקליניקה, אימייל וסיסמה.
2. `LicenseVerifier` בודק מול `licensed_professionals` שהרישיון קיים, שהשם תואם ושהרישיון בתוקף.
3. אם האימות עובר, איש המקצוע נשמר עם **ההתמחות הרשמית מהמאגר** ומחובר מיד. אחרת מוחזרת הודעה ברורה (409).
4. `LicenseVerifier` הוא ממשק. בעתיד אפשר להחליף את המימוש `RegistryLicenseVerifier` בחיפוש במאגר רשמי או בגוגל, בלי לשנות שום קוד אחר.

לדוגמה, אלה רישיונות במאגר שעדיין לא נרשמו ואפשר להדגים איתם הרשמה:
- `נועה פרידמן` / `COS-2020-11873`
- `ד"ר רונית שפירא` / `MD-2015-35102`
- `מאיה גולן` / `COS-2021-12690`
- `שני ביטון` / `COS-2016-09877`

רישיון שפג תוקפו, להדגמת דחייה: `אורית דהן` / `COS-2010-05521`.

## REST API
| פעולה | נתיב | מי |
|---|---|---|
| הרשמה / כניסה / יציאה | `POST /api/users/register`, `POST /api/users/login`, `POST /api/users/logout` | לקוחה |
| הלקוחה המחוברת / התורים שלי | `GET /api/users/me`, `GET /api/users/{id}/appointments` | לקוחה (רק של עצמה) |
| סוגי עור / נושאים | `GET /api/categories` | כולם |
| עצות לקטגוריה (+ הודעה כשאין) | `GET /api/categories/{id}/guide` | כולם |
| תורים פנויים (סינון לפי איש מקצוע / סוג טיפול) | `GET /api/appointments/available?professionalId=&treatmentType=` | כולם |
| סוגי טיפול זמינים | `GET /api/appointments/treatment-types` | כולם |
| שריון תור / ביטול תור עתידי | `POST /api/appointments/{id}/book`, `PATCH /api/appointments/{id}/cancel` | לקוחה |
| אנשי מקצוע / העצות שלהם | `GET /api/professionals?categoryId=`, `GET /api/professionals/{id}/tips` | כולם |
| הרשמת איש מקצוע (עם אימות רישיון) | `POST /api/professionals/register` | איש מקצוע |
| כניסת איש מקצוע | `POST /api/professionals/login`, `GET /api/professionals/me` | איש מקצוע |
| הוספת חלון זמן פנוי | `POST /api/professionals/me/slots` | איש מקצוע |
| פרסום עצה והמלצת מוצר בשמי | `POST /api/professionals/me/tips` | איש מקצוע |
| היומן שלי (כולל שמות הלקוחות) | `GET /api/professionals/me/appointments` | איש מקצוע |

- **בלי התחברות** מוחזר `401`.
- **ניסיון לגשת לנתונים של מישהי אחרת** מחזיר `403`.
- המשתמש המחובר נשמר ב-HTTP Session (עוגייה עם `HttpOnly`).

## עקיבות: מדרישות לקוד
| דרישה (ממסמך הדרישות) | מימוש |
|---|---|
| דרישת משתמש 1: הרשמה והתחברות | `UserService.register/login`, `UserController`, `SessionUser` |
| דרישת משתמש 2 / מערכת 2.1: רשימת נושאים וסוגי עור | `GET /api/categories` מתוך `tip_categories` |
| דרישת מערכת 2.2: עצות + מוצר + שם והתמחות הממליץ | `TipService.guide`: `beauty_tips` עם JOIN ל-`professionals` |
| דרישת מערכת 2.3: "טרם נוספו עצות בקטגוריה זו" | `TipService.NO_TIPS_MESSAGE` |
| דרישת משתמש 3: תורים פנויים לפי סוג טיפול ואיש מקצוע | `GET /api/appointments/available` עם סינון |
| דרישת מערכת 3.1: רק פנויים שמועדם טרם עבר, עם סוג טיפול ושם איש המקצוע | `AppointmentRepository.findAvailable` (`status = AVAILABLE and appointment_time > now`) |
| דרישת מערכת 3.2: בדיקה שעדיין פנוי, סימון כתפוס, שיוך ללקוחה, מניעת כפילות | `AppointmentService.book`: נעילת שורה `SELECT … FOR UPDATE`, ואז `BOOKED` + `user_id` |
| דרישת מערכת 3.3: נעלם מהפנויים ומופיע ב"התורים שלי" | השאילתה מחזירה רק `AVAILABLE`, ו-`GET /api/users/{id}/appointments` |
| דרישת משתמש 4: ביטול תור עתידי | `AppointmentService.cancel`: רק תור של הלקוחה ורק עתידי, והתור חוזר להיות `AVAILABLE` |
| דרישת משתמש 5: חלונות פנויים, פרסום עצות בשמו, צפייה בתורים | `/api/professionals/me/slots`, `/me/tips`, `/me/appointments` |
| דרישת משתמש 6: ניהול תוכן למנהלת | נדחתה לגרסה 2 (לפי התעדוף). בגרסה הראשונה מזינים ישירות למסד הנתונים |
| אילוץ אבטחה: סיסמאות מוצפנות + תקשורת מוצפנת | סיסמאות: BCrypt (`PasswordConfig`). תקשורת: בפיתוח מקומי האפליקציה רצה ב-HTTP. בהעלאה לשרת מפעילים HTTPS (תעודה + `server.ssl.*`) בלי שינוי בקוד |
| הגנה מ-SQL Injection | כל השאילתות דרך Spring Data JPA / Hibernate כ-Prepared Statement עם פרמטרים |
