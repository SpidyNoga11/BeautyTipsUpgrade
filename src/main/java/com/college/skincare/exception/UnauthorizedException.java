package com.college.skincare.exception;

/** הפעולה דורשת התחברות (HTTP 401). */
public class UnauthorizedException extends RuntimeException {
    public UnauthorizedException(String message) {
        super(message);
    }
}
