package com.college.skincare.service;

/**
 * בדיקה האם איש מקצוע שנרשם הוא עוסק מורשה אמיתי.
 * המימוש הנוכחי בודק מול טבלת licensed_professionals (RegistryLicenseVerifier).
 * בעתיד אפשר להחליף אותו במימוש שמחפש במאגר רשמי או בגוגל – בלי לשנות שום קוד אחר.
 */
public interface LicenseVerifier {

    Result verify(String licenseNumber, String fullName);

    /** תוצאת האימות: האם אושר, סיבה לדחייה, והתמחות רשמית מהמאגר. */
    record Result(boolean verified, String reason, String officialSpecialty) {
        public static Result ok(String specialty) {
            return new Result(true, null, specialty);
        }

        public static Result rejected(String reason) {
            return new Result(false, reason, null);
        }
    }
}
