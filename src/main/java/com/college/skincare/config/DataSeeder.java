package com.college.skincare.config;

import com.college.skincare.model.*;
import com.college.skincare.repository.*;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalTime;

/** נתוני דוגמה – נטענים רק כשמסד הנתונים ריק (בהרצה הראשונה). */
@Component
public class DataSeeder implements CommandLineRunner {

    private final ProfessionalRepository professionals;
    private final TipCategoryRepository categories;
    private final BeautyTipRepository tips;
    private final UserRepository users;
    private final AppointmentRepository appointments;
    private final PasswordEncoder encoder;

    public DataSeeder(ProfessionalRepository professionals, TipCategoryRepository categories,
                      BeautyTipRepository tips, UserRepository users, AppointmentRepository appointments,
                      PasswordEncoder encoder) {
        this.professionals = professionals;
        this.categories = categories;
        this.tips = tips;
        this.users = users;
        this.appointments = appointments;
        this.encoder = encoder;
    }

    @Override
    @Transactional
    public void run(String... args) {
        if (categories.count() > 0) {
            return;
        }

        String demoPassword = encoder.encode("123456");
        Professional dana = professionals.save(new Professional("דנה לוי", "קוסמטיקאית מוסמכת – עור שומני ואקנה",
                "dana@example.com", demoPassword, "תל אביב, דיזנגוף 120", "COS-2019-10452"));
        Professional michal = professionals.save(new Professional("ד\"ר מיכל כהן", "רופאת עור – עור רגיש ויבש",
                "michal@example.com", demoPassword, "ירושלים, יפו 97", "MD-2012-33871"));
        Professional yael = professionals.save(new Professional("יעל אברהם", "קוסמטיקאית פרא-רפואית – טיפולי פנים",
                "yael@example.com", demoPassword, "חיפה, שדרות מוריה 45", "PMC-2017-20311"));

        TipCategory oily = categories.save(new TipCategory("עור שומני", "ברק לאורך היום, נקבוביות בולטות ונטייה לפצעונים"));
        TipCategory dry = categories.save(new TipCategory("עור יבש", "תחושת מתיחות, קילוף ומראה עמום"));
        TipCategory combo = categories.save(new TipCategory("עור מעורב", "אזור T שומני ולחיים רגילות או יבשות"));
        TipCategory normal = categories.save(new TipCategory("עור רגיל", "עור מאוזן, ללא שומניות או יובש בולטים"));
        TipCategory sensitive = categories.save(new TipCategory("עור רגיש", "נוטה לאדמומיות, צריבה וגירוי ממוצרים"));
        categories.save(new TipCategory("טיפוח שפתיים", "שפתיים יבשות וסדוקות")); // עדיין בלי עצות – דרישת מערכת 2.3

        tip(oily, dana, "ניקוי בוקר וערב",
                "שטפי את הפנים פעמיים ביום בג'ל ניקוי ייעודי. הימנעי משפשוף חזק – הוא מגרה את בלוטות השומן.",
                "ג'ל ניקוי עם חומצה סליצילית 0.5%");
        tip(oily, dana, "סרום מאזן",
                "2–3 טיפות אחרי הניקוי. תוצאות בברק נראות תוך כ-4 שבועות.", "סרום ניאצינאמיד 10%");
        tip(oily, dana, "גם עור שומני צריך לחות",
                "דילוג על לחות גורם לעור לייצר עוד שומן. בחרי מרקם ג'ל שכתוב עליו non-comedogenic.",
                "ג'ל לחות קליל ללא שומן");
        tip(oily, yael, "הגנה מהשמש",
                "SPF 30 לפחות בכל בוקר, גם בימים מעוננים. מרקם מט מתאים במיוחד.", "קרם הגנה SPF50 מט");

        tip(dry, michal, "ניקוי עדין",
                "ניקוי ללא סבון, במים פושרים ולא חמים. מספיק לנקות פעם אחת בערב.", "חלב ניקוי קרמי");
        tip(dry, michal, "לחות עמוקה",
                "סרום חומצה היאלורונית על עור לח מעט, ומיד אחריו קרם שינעל את הלחות.",
                "סרום חומצה היאלורונית");
        tip(dry, michal, "קרם עשיר",
                "קרם עם סרמידים בוקר וערב. בחורף אפשר שכבה נוספת לפני השינה.", "קרם לחות עשיר עם סרמידים");

        tip(combo, yael, "טיפול לפי אזורים",
                "אפשר להשתמש במוצרים שונים לאזורים שונים: סרום מאזן לאזור ה-T ולחות עשירה יותר ללחיים.",
                "סרום ניאצינאמיד לאזור ה-T");
        tip(combo, yael, "ניקוי מאוזן",
                "ג'ל ניקוי עדין לכל הפנים, עם דגש על אזור ה-T.", "ג'ל ניקוי מאזן");
        tip(combo, dana, "לחות במרקם בינוני",
                "קרם שלא מכביד על אזור ה-T אבל מספיק ללחיים.", "קרם לחות במרקם לוסיון");

        tip(normal, yael, "שגרה בסיסית",
                "ניקוי, לחות והגנה – זה כל מה שצריך. עקביות חשובה יותר מכמות המוצרים.", "קרם לחות בסיסי");
        tip(normal, yael, "הגנה מהשמש כל יום",
                "ההרגל הכי חשוב לשמירה על עור צעיר ובריא.", "קרם הגנה SPF50");

        tip(sensitive, michal, "פחות זה יותר",
                "התחילי עם 3 מוצרים בלבד: ניקוי, לחות והגנה, וכולם ללא בישום.", "קרם לחות ללא בישום");
        tip(sensitive, michal, "בדיקת רגישות",
                "כל מוצר חדש – נסי קודם על אזור קטן בזרוע במשך 24 שעות.", null);
        tip(sensitive, michal, "הגנה מינרלית",
                "קרם הגנה עם zinc oxide או titanium dioxide פחות מגרה עור רגיש.", "קרם הגנה מינרלי SPF50");

        users.save(new User("שירה ישראלי", "shira@example.com", demoPassword, "050-1234567"));

        // חלונות זמן פנויים לדוגמה (בפועל אנשי המקצוע מוסיפים אותם באזור איש המקצוע)
        slots(dana, "טיפול פנים לעור שומני", LocalTime.of(10, 0), LocalTime.of(13, 0));
        slots(michal, "ייעוץ לעור רגיש", LocalTime.of(9, 0), LocalTime.of(12, 0));
        slots(yael, "טיפול פנים מותאם", LocalTime.of(11, 0), LocalTime.of(15, 0));
    }

    /** חלונות פנויים בשבעת ימי העבודה הקרובים (א'–ה'). */
    private void slots(Professional p, String treatment, LocalTime... hours) {
        LocalDate d = LocalDate.now().plusDays(1);
        for (int added = 0; added < 7; d = d.plusDays(1)) {
            if (d.getDayOfWeek() == DayOfWeek.FRIDAY || d.getDayOfWeek() == DayOfWeek.SATURDAY) continue;
            for (LocalTime h : hours) {
                appointments.save(new Appointment(p, d.atTime(h), treatment));
            }
            added++;
        }
    }

    private void tip(TipCategory c, Professional p, String title, String content, String product) {
        tips.save(new BeautyTip(c, p, title, content, product));
    }
}
