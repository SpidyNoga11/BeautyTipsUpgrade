package com.college.skincare.repository;

import com.college.skincare.model.LicensedProfessional;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface LicensedProfessionalRepository extends JpaRepository<LicensedProfessional, Integer> {
    Optional<LicensedProfessional> findByLicenseNumberIgnoreCase(String licenseNumber);
}
