package com.college.skincare.exception;

/** הפרה של כלל עסקי (תור תפוס, איש מקצוע לא מאומת וכו'). */
public class BusinessException extends RuntimeException {
    public BusinessException(String message) {
        super(message);
    }
}
