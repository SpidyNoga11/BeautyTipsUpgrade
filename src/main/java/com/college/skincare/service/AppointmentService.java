package com.college.skincare.service;

import java.time.LocalDateTime;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.college.skincare.dto.Dtos.AppointmentResponse;
import com.college.skincare.dto.Dtos.SlotRequest;
import com.college.skincare.exception.BusinessException;
import com.college.skincare.exception.ForbiddenException;
import com.college.skincare.exception.NotFoundException;
import com.college.skincare.model.Appointment;
import com.college.skincare.model.AppointmentStatus;
import com.college.skincare.model.Professional;
import com.college.skincare.model.User;
import com.college.skincare.repository.AppointmentRepository;

/** תורים: חלונות זמן שאיש המקצוע מפרסם, ושריון/ביטול על ידי הלקוחה. */
@Service
@Transactional
public class AppointmentService {

    private final AppointmentRepository appointments;
    private final ProfessionalService professionalService;
    private final UserService userService;

    public AppointmentService(AppointmentRepository appointments, ProfessionalService professionalService,
                              UserService userService) {
        this.appointments = appointments;
        this.professionalService = professionalService;
        this.userService = userService;
    }

    /** דרישת מערכת 3.1: רק תורים פנויים שמועדם טרם עבר, לפי איש מקצוע ו/או סוג טיפול. */
    @Transactional(readOnly = true)
    public List<AppointmentResponse> available(Integer professionalId, String treatmentType) {
        String type = treatmentType == null || treatmentType.isBlank() ? null : treatmentType.trim();
        return appointments.findAvailable(LocalDateTime.now(), professionalId, type)
                .stream().map(AppointmentResponse::of).toList();
    }

    @Transactional(readOnly = true)
    public List<String> availableTreatmentTypes() {
        return appointments.findAvailableTreatmentTypes(LocalDateTime.now());
    }

    /**
     * דרישות מערכת 3.2–3.3: נועלים את שורת התור, בודקים שהוא עדיין פנוי ועתידי,
     * מסמנים אותו כתפוס (BOOKED) ומשייכים לחשבון הלקוחה. מרגע זה הוא לא מופיע ברשימת הפנויים.
     */
    public AppointmentResponse book(Integer appointmentId, Integer userId) {
        User client = userService.get(userId);
        Appointment a = appointments.findByIdForUpdate(appointmentId)
                .orElseThrow(() -> new NotFoundException("תור " + appointmentId + " לא נמצא"));
        if (a.getStatus() != AppointmentStatus.AVAILABLE) {
            throw new BusinessException("התור כבר נתפס – בחרי מועד אחר");
        }
        if (!a.getAppointmentTime().isAfter(LocalDateTime.now())) {
            throw new BusinessException("מועד התור כבר עבר");
        }
        a.book(client);
        return AppointmentResponse.of(a);
    }

    /** דרישת משתמש 4: לקוחה מבטלת תור עתידי שהיא עצמה קבעה – והתור חוזר להיות פנוי. */
    public AppointmentResponse cancel(Integer appointmentId, Integer userId) {
        Appointment a = appointments.findByIdForUpdate(appointmentId)
                .orElseThrow(() -> new NotFoundException("תור " + appointmentId + " לא נמצא"));
        if (a.getStatus() != AppointmentStatus.BOOKED || a.getUser() == null || !a.getUser().getId().equals(userId)) {
            throw new ForbiddenException("אפשר לבטל רק תור שקבעת בעצמך");
        }
        if (!a.getAppointmentTime().isAfter(LocalDateTime.now())) {
            throw new BusinessException("אפשר לבטל רק תור עתידי");
        }
        a.release();
        return AppointmentResponse.of(a);
    }

    @Transactional(readOnly = true)
    public List<AppointmentResponse> forUser(Integer userId) {
        userService.get(userId);
        return appointments.findByUserIdOrderByAppointmentTimeAsc(userId)
                .stream().map(AppointmentResponse::of).toList();
    }

    /** דרישת משתמש 5: איש מקצוע מוסיף חלון זמן פנוי ליומן שלו. */
    public AppointmentResponse addSlot(Integer professionalId, SlotRequest r) {
        Professional pro = professionalService.get(professionalId);
        LocalDateTime time = r.appointmentTime().withSecond(0).withNano(0);
        if (!time.isAfter(LocalDateTime.now())) {
            throw new BusinessException("המועד חייב להיות בעתיד");
        }
        if (appointments.existsByProfessionalIdAndAppointmentTime(professionalId, time)) {
            throw new BusinessException("כבר קיים ביומן שלך חלון זמן במועד הזה");
        }
        return AppointmentResponse.of(appointments.save(new Appointment(pro, time, r.treatmentType().trim())));
    }

    /** דרישת משתמש 5: איש מקצוע צופה ביומן שלו – חלונות פנויים ותורים שנקבעו (כולל שם הלקוחה). */
    @Transactional(readOnly = true)
    public List<AppointmentResponse> forProfessional(Integer professionalId) {
        return appointments.findByProfessionalIdOrderByAppointmentTimeAsc(professionalId)
                .stream().map(AppointmentResponse::of).toList();
    }
        /**
     * מחיקת חלון זמן על ידי איש המקצוע: רק חלון שלו, ורק אם הוא עדיין פנוי
     * (תור שכבר נקבע ללקוחה לא נמחק – כדי שהיא לא תגלה שהתור שלה נעלם).
     */
    public void deleteSlot(Integer professionalId, Integer appointmentId) {
        Appointment a = appointments.findByIdForUpdate(appointmentId)
                .orElseThrow(() -> new NotFoundException("תור " + appointmentId + " לא נמצא"));
        if (!a.getProfessional().getId().equals(professionalId)) {
            throw new ForbiddenException("אפשר למחוק רק חלונות זמן מהיומן שלך");
        }
        if (a.getStatus() != AppointmentStatus.AVAILABLE) {
            throw new BusinessException("לא ניתן למחוק תור שכבר נקבע ללקוחה");
        }
        appointments.delete(a);
    }
}
