package com.college.skincare.service;

import com.college.skincare.dto.Dtos.LoginRequest;
import com.college.skincare.dto.Dtos.ProfessionalRegisterRequest;
import com.college.skincare.dto.Dtos.ProfessionalResponse;
import com.college.skincare.exception.BusinessException;
import com.college.skincare.exception.NotFoundException;
import com.college.skincare.model.Professional;
import com.college.skincare.repository.ProfessionalRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/** אנשי מקצוע: רשימה, פרטים והתחברות לאזור איש המקצוע. */
@Service
@Transactional(readOnly = true)
public class ProfessionalService {

    private final ProfessionalRepository professionals;
    private final PasswordEncoder encoder;
    private final LicenseVerifier licenseVerifier;

    public ProfessionalService(ProfessionalRepository professionals, PasswordEncoder encoder,
                               LicenseVerifier licenseVerifier) {
        this.professionals = professionals;
        this.encoder = encoder;
        this.licenseVerifier = licenseVerifier;
    }

    /**
     * הרשמת איש מקצוע: קודם בודקים שהוא עוסק מורשה (רישיון קיים, שם תואם, בתוקף),
     * ורק אז שומרים אותו – עם ההתמחות הרשמית מהמאגר ומיקום הקליניקה שהזין.
     */
    @Transactional
    public ProfessionalResponse register(ProfessionalRegisterRequest r) {
        String email = r.email().trim().toLowerCase();
        String license = r.licenseNumber().trim().toUpperCase();
        if (professionals.existsByEmailIgnoreCase(email)) {
            throw new BusinessException("כתובת האימייל כבר רשומה במערכת");
        }
        if (professionals.existsByLicenseNumberIgnoreCase(license)) {
            throw new BusinessException("כבר קיים חשבון עם מספר הרישיון הזה");
        }
        LicenseVerifier.Result check = licenseVerifier.verify(license, r.fullName());
        if (!check.verified()) {
            throw new BusinessException(check.reason());
        }
        Professional p = new Professional(r.fullName().trim(), check.officialSpecialty(), email,
                encoder.encode(r.password()), r.clinicLocation().trim(), license);
        return ProfessionalResponse.of(professionals.save(p));
    }

    /** כל אנשי המקצוע, או רק אלה שכתבו עצות בקטגוריה מסוימת. */
    public List<ProfessionalResponse> list(Integer categoryId) {
        List<Professional> list = categoryId == null
                ? professionals.findAll()
                : professionals.findByTipCategory(categoryId);
        return list.stream().map(ProfessionalResponse::of).toList();
    }

    public ProfessionalResponse getById(Integer id) {
        return ProfessionalResponse.of(get(id));
    }

    /** כניסת איש מקצוע – הסיסמה נבדקת מול ה-hash (BCrypt). */
    public ProfessionalResponse login(LoginRequest r) {
        Professional p = professionals.findByEmailIgnoreCase(r.email().trim())
                .filter(x -> encoder.matches(r.password(), x.getPasswordHash()))
                .orElseThrow(() -> new BusinessException("אימייל או סיסמה שגויים"));
        return ProfessionalResponse.of(p);
    }

    Professional get(Integer id) {
        return professionals.findById(id).orElseThrow(() -> notFound(id));
    }

    /** הודעת "לא נמצא" אחידה לאיש מקצוע – בשימוש בכל השירותים. */
    static NotFoundException notFound(Integer id) {
        return new NotFoundException("איש מקצוע " + id + " לא נמצא");
    }
}
