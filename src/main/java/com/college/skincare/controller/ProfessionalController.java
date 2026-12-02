package com.college.skincare.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.SessionAttribute;

import com.college.skincare.dto.Dtos.*;
import com.college.skincare.dto.Dtos.AppointmentResponse;
import com.college.skincare.dto.Dtos.LoginRequest;
import com.college.skincare.dto.Dtos.ProfessionalRegisterRequest;
import com.college.skincare.dto.Dtos.ProfessionalResponse;
import com.college.skincare.dto.Dtos.SlotRequest;
import com.college.skincare.dto.Dtos.TipRequest;
import com.college.skincare.dto.Dtos.TipResponse;
import com.college.skincare.service.AppointmentService;
import com.college.skincare.service.ProfessionalService;
import com.college.skincare.service.TipService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;

/** אנשי מקצוע: רשימה ציבורית + אזור איש המקצוע (דרישת משתמש 5). */
@RestController
@RequestMapping("/api/professionals")
public class ProfessionalController {

    private final ProfessionalService professionals;
    private final AppointmentService appointments;
    private final TipService tips;

    public ProfessionalController(ProfessionalService professionals, AppointmentService appointments,
                                  TipService tips) {
        this.professionals = professionals;
        this.appointments = appointments;
        this.tips = tips;
    }

    // ---------- ציבורי ----------

    /** כל אנשי המקצוע, או רק אלה שכתבו עצות בקטגוריה מסוימת. */
    @GetMapping
    public List<ProfessionalResponse> list(@RequestParam(required = false) Integer categoryId) {
        return professionals.list(categoryId);
    }

    @GetMapping("/{id}")
    public ProfessionalResponse get(@PathVariable Integer id) {
        return professionals.getById(id);
    }

    @GetMapping("/{id}/tips")
    public List<TipResponse> tipsOf(@PathVariable Integer id) {
        return tips.tipsByProfessional(id);
    }

    // ---------- אזור איש המקצוע (דורש התחברות כאיש מקצוע) ----------

    /** הרשמת איש מקצוע – רק אם נמצא במאגר המורשים. אחרי ההרשמה הוא מחובר מיד. */
    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public ProfessionalResponse register(@Valid @RequestBody ProfessionalRegisterRequest request,
                                         HttpServletRequest http) {
        ProfessionalResponse p = professionals.register(request);
        SessionUser.login(http, SessionUser.PROFESSIONAL, p.id());
        return p;
    }

    @PostMapping("/login")
    public ProfessionalResponse login(@Valid @RequestBody LoginRequest request, HttpServletRequest http) {
        ProfessionalResponse p = professionals.login(request);
        SessionUser.login(http, SessionUser.PROFESSIONAL, p.id());
        return p;
    }

    @GetMapping("/me")
    public ProfessionalResponse me(@SessionAttribute(name = SessionUser.PROFESSIONAL, required = false) Integer me) {
        return professionals.getById(SessionUser.requireProfessional(me));
    }

    /** הוספת חלון זמן פנוי ליומן. */
    @PostMapping("/me/slots")
    @ResponseStatus(HttpStatus.CREATED)
    public AppointmentResponse addSlot(@Valid @RequestBody SlotRequest request,
                                       @SessionAttribute(name = SessionUser.PROFESSIONAL, required = false) Integer me) {
        return appointments.addSlot(SessionUser.requireProfessional(me), request);
    }

    /** היומן שלי: חלונות פנויים ותורים שנקבעו. */
    @GetMapping("/me/appointments")
    public List<AppointmentResponse> myAppointments(
            @SessionAttribute(name = SessionUser.PROFESSIONAL, required = false) Integer me) {
        return appointments.forProfessional(SessionUser.requireProfessional(me));
    }

    /** פרסום עצה והמלצת מוצר תחת השם של איש המקצוע המחובר. */
    @PostMapping("/me/tips")
    @ResponseStatus(HttpStatus.CREATED)
    public TipResponse addTip(@Valid @RequestBody TipRequest request,
                              @SessionAttribute(name = SessionUser.PROFESSIONAL, required = false) Integer me) {
        return tips.addTip(request, SessionUser.requireProfessional(me));
    }
        /** מחיקת חלון זמן פנוי מהיומן שלי. */
    @DeleteMapping("/me/slots/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteSlot(@PathVariable Integer id,
                           @SessionAttribute(name = SessionUser.PROFESSIONAL, required = false) Integer me) {
        appointments.deleteSlot(SessionUser.requireProfessional(me), id);
    }
}
