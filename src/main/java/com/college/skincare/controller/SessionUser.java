package com.college.skincare.controller;

import com.college.skincare.exception.ForbiddenException;
import com.college.skincare.exception.UnauthorizedException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

/**
 * ניהול המשתמש המחובר דרך HTTP Session (עוגיית JSESSIONID בדפדפן).
 * לקוחה נשמרת תחת USER, איש מקצוע תחת PROFESSIONAL – כך השרת, ולא הדפדפן, קובע מי מבצע את הפעולה.
 */
final class SessionUser {

    static final String USER = "userId";
    static final String PROFESSIONAL = "professionalId";

    private SessionUser() {
    }

    /** כניסה: יוצרים session חדש (מונע Session Fixation) ושומרים בו את ה-id לפי התפקיד. */
    static void login(HttpServletRequest request, String role, Integer id) {
        HttpSession old = request.getSession(false);
        if (old != null) {
            old.invalidate();
        }
        request.getSession(true).setAttribute(role, id);
    }

    static void logout(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
    }

    /** מחזיר את ה-id של הלקוחה המחוברת, או 401. */
    static Integer requireUser(Integer sessionUserId) {
        if (sessionUserId == null) {
            throw new UnauthorizedException("יש להתחבר כלקוחה כדי לבצע פעולה זו");
        }
        return sessionUserId;
    }

    /** מחזיר את ה-id של איש המקצוע המחובר, או 401. */
    static Integer requireProfessional(Integer sessionProfessionalId) {
        if (sessionProfessionalId == null) {
            throw new UnauthorizedException("יש להתחבר כאיש מקצוע כדי לבצע פעולה זו");
        }
        return sessionProfessionalId;
    }

    /** מוודא שהלקוחה המחוברת ניגשת רק לנתונים של עצמה (אחרת 403). */
    static void requireSelf(Integer sessionUserId, Integer requestedId) {
        if (!requireUser(sessionUserId).equals(requestedId)) {
            throw new ForbiddenException("אין הרשאה לצפות בנתונים של משתמשת אחרת");
        }
    }
}
