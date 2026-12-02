package com.college.skincare.model;

/**
 * ערכי עמודת status (ENUM) בטבלת appointments.
 * AVAILABLE – חלון זמן פנוי שאיש המקצוע פרסם (user_id ריק).
 * BOOKED    – התור נקבע ושויך ללקוחה (user_id מלא).
 */
public enum AppointmentStatus {
    AVAILABLE,
    BOOKED
}
