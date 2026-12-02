package com.college.skincare.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

/**
 * טבלת appointments – חלון זמן לטיפול אצל איש מקצוע.
 * איש המקצוע יוצר את החלון כפנוי (AVAILABLE), ולקוחה משריינת אותו (BOOKED).
 */
@Entity
@Table(name = "appointments")
public class Appointment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne(optional = false, fetch = FetchType.EAGER)
    @JoinColumn(name = "professional_id", nullable = false)
    private Professional professional;

    @Column(name = "appointment_time", nullable = false)
    private LocalDateTime appointmentTime;

    @Column(name = "treatment_type", nullable = false, length = 100)
    private String treatmentType;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false)
    private AppointmentStatus status;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "user_id")
    private User user;

    protected Appointment() {
    }

    /** חלון זמן פנוי חדש שאיש המקצוע מוסיף ליומן. */
    public Appointment(Professional professional, LocalDateTime appointmentTime, String treatmentType) {
        this.professional = professional;
        this.appointmentTime = appointmentTime;
        this.treatmentType = treatmentType;
        this.status = AppointmentStatus.AVAILABLE;
    }

    /** שריון התור ללקוחה: מסומן כתפוס ומשויך לחשבון שלה. */
    public void book(User client) {
        this.user = client;
        this.status = AppointmentStatus.BOOKED;
    }

    /** ביטול: התור חוזר להיות פנוי לשאר הלקוחות. */
    public void release() {
        this.user = null;
        this.status = AppointmentStatus.AVAILABLE;
    }

    public Integer getId() { return id; }
    public Professional getProfessional() { return professional; }
    public LocalDateTime getAppointmentTime() { return appointmentTime; }
    public String getTreatmentType() { return treatmentType; }
    public AppointmentStatus getStatus() { return status; }
    public User getUser() { return user; }
}
