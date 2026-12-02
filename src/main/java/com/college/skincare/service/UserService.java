package com.college.skincare.service;

import com.college.skincare.dto.Dtos.*;
import com.college.skincare.exception.BusinessException;
import com.college.skincare.exception.NotFoundException;
import com.college.skincare.model.User;
import com.college.skincare.repository.UserRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** דרישת משתמש 1: הרשמה והתחברות של לקוחות. */
@Service
@Transactional
public class UserService {

    private final UserRepository users;
    private final PasswordEncoder encoder;

    public UserService(UserRepository users, PasswordEncoder encoder) {
        this.users = users;
        this.encoder = encoder;
    }

    /** הרשמה – הסיסמה נשמרת רק כ-hash (BCrypt) בעמודת password_hash. */
    public UserResponse register(RegisterRequest r) {
        String email = r.email().trim().toLowerCase();
        if (users.existsByEmailIgnoreCase(email)) {
            throw new BusinessException("כתובת האימייל כבר רשומה במערכת");
        }
        User u = new User(r.fullName().trim(), email, encoder.encode(r.password()), blankToNull(r.phone()));
        return UserResponse.of(users.save(u));
    }

    @Transactional(readOnly = true)
    public UserResponse login(LoginRequest r) {
        User u = users.findByEmailIgnoreCase(r.email().trim())
                .filter(x -> encoder.matches(r.password(), x.getPasswordHash()))
                .orElseThrow(() -> new BusinessException("אימייל או סיסמה שגויים"));
        return UserResponse.of(u);
    }

    @Transactional(readOnly = true)
    public UserResponse getById(Integer id) {
        return UserResponse.of(get(id));
    }

    User get(Integer id) {
        return users.findById(id).orElseThrow(() -> new NotFoundException("משתמשת " + id + " לא נמצאה"));
    }

    private static String blankToNull(String s) {
        return s == null || s.isBlank() ? null : s.trim();
    }
}
