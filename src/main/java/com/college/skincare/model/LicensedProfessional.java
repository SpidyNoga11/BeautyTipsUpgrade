package com.college.skincare.model;

import jakarta.persistence.*;
import java.time.LocalDate;

/**
 * טבלת licensed_professionals – מאגר אנשי המקצוע המורשים (רישיון בתוקף).
 * הרשמה של איש מקצוע מאושרת רק אם הרישיון והשם שלו מופיעים כאן.
 */
@Entity
@Table(name = "licensed_professionals")
public class LicensedProfessional {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "license_number", nullable = false, length = 30, unique = true)
    private String licenseNumber;

    @Column(name = "full_name", nullable = false, length = 100)
    private String fullName;

    @Column(name = "specialty", nullable = false, length = 100)
    private String specialty;

    @Column(name = "clinic_city", length = 100)
    private String clinicCity;

    @Column(name = "issued_by", nullable = false, length = 100)
    private String issuedBy;

    @Column(name = "valid_until", nullable = false)
    private LocalDate validUntil;

    protected LicensedProfessional() {
    }

    public Integer getId() { return id; }
    public String getLicenseNumber() { return licenseNumber; }
    public String getFullName() { return fullName; }
    public String getSpecialty() { return specialty; }
    public String getClinicCity() { return clinicCity; }
    public String getIssuedBy() { return issuedBy; }
    public LocalDate getValidUntil() { return validUntil; }
}
