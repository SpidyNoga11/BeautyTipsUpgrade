package com.college.skincare.controller;

import com.college.skincare.dto.Dtos.AppointmentResponse;
import com.college.skincare.service.AppointmentService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/** דרישות משתמש 3–4: צפייה בתורים פנויים, שריון וביטול. */
@RestController
@RequestMapping("/api/appointments")
public class AppointmentController {

    private final AppointmentService appointments;

    public AppointmentController(AppointmentService appointments) {
        this.appointments = appointments;
    }

    /** תורים פנויים ועתידיים בלבד, עם סינון אופציונלי לפי איש מקצוע וסוג טיפול. */
    @GetMapping("/available")
    public List<AppointmentResponse> available(@RequestParam(required = false) Integer professionalId,
                                               @RequestParam(required = false) String treatmentType) {
        return appointments.available(professionalId, treatmentType);
    }

    /** סוגי הטיפול שיש להם כרגע תורים פנויים (לסינון). */
    @GetMapping("/treatment-types")
    public List<String> treatmentTypes() {
        return appointments.availableTreatmentTypes();
    }

    /** שריון תור ללקוחה המחוברת. */
    @PostMapping("/{id}/book")
    public AppointmentResponse book(@PathVariable Integer id,
                                    @SessionAttribute(name = SessionUser.USER, required = false) Integer me) {
        return appointments.book(id, SessionUser.requireUser(me));
    }

    /** ביטול תור עתידי של הלקוחה המחוברת. */
    @PatchMapping("/{id}/cancel")
    public AppointmentResponse cancel(@PathVariable Integer id,
                                      @SessionAttribute(name = SessionUser.USER, required = false) Integer me) {
        return appointments.cancel(id, SessionUser.requireUser(me));
    }
}
