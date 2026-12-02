package com.college.skincare.dto;

import com.college.skincare.model.*;
import jakarta.validation.constraints.*;

import java.time.LocalDateTime;
import java.util.List;

/** אובייקטי בקשה ותשובה של ה-API. (password_hash לעולם לא נשלח החוצה.) */
public final class Dtos {

    private Dtos() {
    }

    // ---------- בקשות ----------

    /** דרישת משתמש 1: הרשמת לקוחה. */
    public record RegisterRequest(
            @NotBlank(message = "שם מלא הוא שדה חובה") @Size(max = 100, message = "שם מלא עד 100 תווים") String fullName,
            @NotBlank(message = "אימייל הוא שדה חובה") @Email(message = "כתובת אימייל לא תקינה")
            @Size(max = 120, message = "אימייל עד 120 תווים") String email,
            @NotBlank(message = "סיסמה היא שדה חובה") @Size(min = 6, max = 72, message = "סיסמה באורך 6–72 תווים") String password,
            @Pattern(regexp = "^0\\d{1,2}-?\\d{7}$", message = "מספר טלפון לא תקין") String phone) {
    }

    /** כניסה – משמש גם ללקוחות וגם לאנשי מקצוע. */
    public record LoginRequest(
            @NotBlank(message = "אימייל הוא שדה חובה") @Email(message = "כתובת אימייל לא תקינה") String email,
            @NotBlank(message = "סיסמה היא שדה חובה") String password) {
    }

    /**
     * הרשמת איש מקצוע. הרישיון והשם נבדקים מול מאגר אנשי המקצוע המורשים;
     * ההתמחות נלקחת מהמאגר (מידע רשמי), ומיקום הקליניקה מוזן על ידי איש המקצוע.
     */
    public record ProfessionalRegisterRequest(
            @NotBlank(message = "שם מלא הוא שדה חובה") @Size(max = 100, message = "שם מלא עד 100 תווים") String fullName,
            @NotBlank(message = "מספר רישיון הוא שדה חובה") @Size(max = 30, message = "מספר רישיון עד 30 תווים") String licenseNumber,
            @NotBlank(message = "מיקום הקליניקה הוא שדה חובה") @Size(max = 150, message = "מיקום הקליניקה עד 150 תווים") String clinicLocation,
            @NotBlank(message = "אימייל הוא שדה חובה") @Email(message = "כתובת אימייל לא תקינה")
            @Size(max = 120, message = "אימייל עד 120 תווים") String email,
            @NotBlank(message = "סיסמה היא שדה חובה") @Size(min = 6, max = 72, message = "סיסמה באורך 6–72 תווים") String password) {
    }

    /** דרישת משתמש 5: איש מקצוע מפרסם עצה והמלצת מוצר תחת שמו (איש המקצוע נקבע לפי ה-session). */
    public record TipRequest(
            @NotNull(message = "יש לבחור קטגוריה") Integer categoryId,
            @NotBlank(message = "כותרת העצה היא שדה חובה") @Size(max = 150, message = "כותרת עד 150 תווים") String tipTitle,
            @NotBlank(message = "תוכן העצה הוא שדה חובה") String content,
            @Size(max = 150, message = "שם המוצר עד 150 תווים") String recommendedProduct) {
    }

    /** דרישת משתמש 5: איש מקצוע מוסיף חלון זמן פנוי ליומן. */
    public record SlotRequest(
            @NotNull(message = "יש לבחור מועד") @Future(message = "המועד חייב להיות בעתיד") LocalDateTime appointmentTime,
            @NotBlank(message = "יש לציין סוג טיפול") @Size(max = 100, message = "סוג טיפול עד 100 תווים") String treatmentType) {
    }

    // ---------- תשובות ----------

    public record UserResponse(Integer id, String fullName, String email, String phone, LocalDateTime createdAt) {
        public static UserResponse of(User u) {
            return new UserResponse(u.getId(), u.getFullName(), u.getEmail(), u.getPhone(), u.getCreatedAt());
        }
    }

    /** פרטי איש מקצוע לתצוגה ציבורית (בלי אימייל וסיסמה). */
    public record ProfessionalResponse(Integer id, String fullName, String specialty, String clinicLocation,
                                       String licenseNumber) {
        public static ProfessionalResponse of(Professional p) {
            return new ProfessionalResponse(p.getId(), p.getFullName(), p.getSpecialty(), p.getClinicLocation(),
                    p.getLicenseNumber());
        }
    }

    public record CategoryResponse(Integer id, String title, String description) {
        public static CategoryResponse of(TipCategory c) {
            return new CategoryResponse(c.getId(), c.getTitle(), c.getDescription());
        }
    }

    public record TipResponse(Integer id, Integer categoryId, String categoryTitle, String tipTitle, String content,
                              String recommendedProduct, Integer professionalId, String professionalName,
                              String professionalSpecialty) {
        public static TipResponse of(BeautyTip t) {
            return new TipResponse(t.getId(), t.getCategory().getId(), t.getCategory().getTitle(), t.getTipTitle(),
                    t.getContent(), t.getRecommendedProduct(), t.getProfessional().getId(),
                    t.getProfessional().getFullName(), t.getProfessional().getSpecialty());
        }
    }

    /**
     * דרישות מערכת 2.1–2.3: הקטגוריה, העצות (עם המוצר ושם/התמחות הממליץ), אנשי המקצוע,
     * והודעה ברורה כשעדיין אין עצות.
     */
    public record GuideResponse(CategoryResponse category, List<TipResponse> tips,
                                List<ProfessionalResponse> professionals, String emptyMessage) {
    }

    public record AppointmentResponse(Integer id, Integer professionalId, String professionalName,
                                      String professionalSpecialty, String clinicLocation, LocalDateTime appointmentTime,
                                      String treatmentType, AppointmentStatus status,
                                      Integer userId, String userName, String userPhone) {

        /** תצוגה מלאה – ללקוחה על התור שלה, או לאיש המקצוע על היומן שלו. */
        public static AppointmentResponse of(Appointment a) {
            User u = a.getUser();
            Professional p = a.getProfessional();
            return new AppointmentResponse(a.getId(), p.getId(), p.getFullName(), p.getSpecialty(),
                    p.getClinicLocation(), a.getAppointmentTime(), a.getTreatmentType(), a.getStatus(),
                    u == null ? null : u.getId(), u == null ? null : u.getFullName(), u == null ? null : u.getPhone());
        }
    }
}
