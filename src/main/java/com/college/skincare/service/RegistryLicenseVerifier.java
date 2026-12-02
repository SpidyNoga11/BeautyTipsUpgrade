package com.college.skincare.service;

import com.college.skincare.model.LicensedProfessional;
import com.college.skincare.repository.LicensedProfessionalRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.Optional;

/** אימות רישיון מול מאגר אנשי המקצוע המורשים (טבלת licensed_professionals). */
@Service
@Transactional(readOnly = true)
public class RegistryLicenseVerifier implements LicenseVerifier {

    private final LicensedProfessionalRepository registry;

    public RegistryLicenseVerifier(LicensedProfessionalRepository registry) {
        this.registry = registry;
    }

    @Override
    public Result verify(String licenseNumber, String fullName) {
        Optional<LicensedProfessional> found = registry.findByLicenseNumberIgnoreCase(licenseNumber.trim());
        if (found.isEmpty()) {
            return Result.rejected("מספר הרישיון לא נמצא במאגר אנשי המקצוע המורשים");
        }
        LicensedProfessional lic = found.get();
        if (!normalize(lic.getFullName()).equals(normalize(fullName))) {
            return Result.rejected("השם אינו תואם לשם בעל/ת הרישיון במאגר");
        }
        if (lic.getValidUntil().isBefore(LocalDate.now())) {
            return Result.rejected("תוקף הרישיון פג – לא ניתן להירשם כאיש/ת מקצוע");
        }
        return Result.ok(lic.getSpecialty());
    }

    /** השוואת שמות גמישה: בלי "ד"ר", בלי רווחים כפולים ובלי הבדלי גרשיים. */
    static String normalize(String name) {
        return name.replace('״', '"').replace('”', '"').replace('“', '"')
                .replaceFirst("^\\s*ד\"ר\\s+", "")
                .replaceAll("\\s+", " ")
                .trim()
                .toLowerCase();
    }
}
