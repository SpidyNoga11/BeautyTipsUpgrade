package com.college.skincare.controller;

import com.college.skincare.dto.Dtos.*;
import com.college.skincare.service.AppointmentService;
import com.college.skincare.service.UserService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/** דרישות משתמש 1, 3 ו-4 מצד הלקוחה: הרשמה, התחברות ו"התורים שלי". */
@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService users;
    private final AppointmentService appointments;

    public UserController(UserService users, AppointmentService appointments) {
        this.users = users;
        this.appointments = appointments;
    }

    /** הרשמה – והלקוחה מחוברת מיד. */
    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public UserResponse register(@Valid @RequestBody RegisterRequest request, HttpServletRequest http) {
        UserResponse u = users.register(request);
        SessionUser.login(http, SessionUser.USER, u.id());
        return u;
    }

    @PostMapping("/login")
    public UserResponse login(@Valid @RequestBody LoginRequest request, HttpServletRequest http) {
        UserResponse u = users.login(request);
        SessionUser.login(http, SessionUser.USER, u.id());
        return u;
    }

    /** יציאה (משמש גם לאיש מקצוע). */
    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void logout(HttpServletRequest http) {
        SessionUser.logout(http);
    }

    /** הלקוחה המחוברת כרגע (401 אם אין). */
    @GetMapping("/me")
    public UserResponse me(@SessionAttribute(name = SessionUser.USER, required = false) Integer me) {
        return users.getById(SessionUser.requireUser(me));
    }

    @GetMapping("/{id}")
    public UserResponse get(@PathVariable Integer id,
                            @SessionAttribute(name = SessionUser.USER, required = false) Integer me) {
        SessionUser.requireSelf(me, id);
        return users.getById(id);
    }

    /** "התורים שלי" – רק של הלקוחה המחוברת. */
    @GetMapping("/{id}/appointments")
    public List<AppointmentResponse> appointments(@PathVariable Integer id,
                                                  @SessionAttribute(name = SessionUser.USER, required = false) Integer me) {
        SessionUser.requireSelf(me, id);
        return appointments.forUser(id);
    }
}
