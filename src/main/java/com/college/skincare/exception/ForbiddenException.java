package com.college.skincare.exception;

/** המשתמשת מחוברת אבל אין לה הרשאה לפעולה הזו (HTTP 403). */
public class ForbiddenException extends RuntimeException {
    public ForbiddenException(String message) {
        super(message);
    }
}
