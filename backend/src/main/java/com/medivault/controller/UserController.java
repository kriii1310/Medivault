
package com.medivault.controller;

import com.medivault.dto.ApiResponse;
import com.medivault.dto.ChangePasswordRequest;
import com.medivault.model.User;
import com.medivault.repository.UserRepository;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/user")
@RequiredArgsConstructor
public class UserController {

    private final UserRepository  userRepository;
    private final PasswordEncoder passwordEncoder;

    /**
     * GET /api/user/profile
     * Returns the logged-in user's profile data
     */
    @GetMapping("/profile")
    public ResponseEntity<?> getProfile(@AuthenticationPrincipal User user) {
        return ResponseEntity.ok(Map.of(
                "name",  user.getName(),
                "email", user.getEmail(),
                "role",  user.getRole().name()
        ));
    }

    /**
     * PUT /api/user/profile
     * Update display name
     */
    @PutMapping("/profile")
    public ResponseEntity<?> updateProfile(
            @AuthenticationPrincipal User user,
            @RequestBody Map<String, String> body) {

        String name = body.get("name");
        if (name == null || name.trim().length() < 2) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("Name must be at least 2 characters"));
        }

        user.setName(name.trim());
        userRepository.save(user);

        return ResponseEntity.ok(ApiResponse.ok("Profile updated successfully", null));
    }

    /**
     * POST /api/user/change-password
     * Change password — requires current password to verify
     */
    @PostMapping("/change-password")
    public ResponseEntity<?> changePassword(
            @AuthenticationPrincipal User user,
            @Valid @RequestBody ChangePasswordRequest request) {

        // ── Verify current password ──
        if (!passwordEncoder.matches(request.getCurrentPassword(), user.getPassword())) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("Incorrect current password"));
        }

        // ── Prevent reuse of same password ──
        if (passwordEncoder.matches(request.getNewPassword(), user.getPassword())) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("New password must be different from current password"));
        }

        // ── Save new password ──
        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);

        return ResponseEntity.ok(ApiResponse.ok("Password changed successfully", null));
    }
}