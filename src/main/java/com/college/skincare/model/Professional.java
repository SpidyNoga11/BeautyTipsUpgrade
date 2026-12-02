package com.college.skincare.model;

import jakarta.persistence.*;

/** טבלת professionals – אנשי מקצוע מוסמכים (עם חשבון כניסה משלהם). */
@Entity
@Table(name = "professionals")
public class Professional {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "full_name", nullable = false, length = 100)
    private String fullName;

    @Column(name = "specialty", nullable = false, length = 100)
    private String specialty;

    @Column(name = "email", nullable = false, length = 120, unique = true)
    private String email;

    @Column(name = "password_hash", nullable = false, length = 255)
    private String passwordHash;

    /** מיקום הקליניקה (עיר וכתובת). */
    @Column(name = "clinic_location", length = 150)
    private String clinicLocation;

    /** מספר הרישיון – אומת מול טבלת licensed_professionals בזמן ההרשמה. */
    @Column(name = "license_number", length = 30, unique = true)
    private String licenseNumber;

    protected Professional() {
    }

    public Professional(String fullName, String specialty, String email, String passwordHash,
                        String clinicLocation, String licenseNumber) {
        this.fullName = fullName;
        this.specialty = specialty;
        this.email = email;
        this.passwordHash = passwordHash;
        this.clinicLocation = clinicLocation;
        this.licenseNumber = licenseNumber;
    }

    public Integer getId() { return id; }
    public String getFullName() { return fullName; }
    public String getSpecialty() { return specialty; }
    public String getEmail() { return email; }
    public String getPasswordHash() { return passwordHash; }
    public String getClinicLocation() { return clinicLocation; }
    public String getLicenseNumber() { return licenseNumber; }
}
