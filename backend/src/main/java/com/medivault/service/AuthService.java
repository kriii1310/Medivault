package com.medivault.service;

import com.medivault.dto.*;
import com.medivault.model.OtpRecord;
import com.medivault.model.User;
import com.medivault.repository.UserRepository;
import com.medivault.security.JwtUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class AuthService {

    private final UserRepository userRepository;
    private final OtpService otpService;
    private final EmailService emailService;
    private final JwtUtil jwtUtil;
    private final PasswordEncoder passwordEncoder;

    // Step 1: Validate data and send OTP
    public ApiResponse initiateRegistration(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new RuntimeException("Email is already registered. Please login.");
        }

        String hashedPassword = passwordEncoder.encode(request.getPassword());
        otpService.sendRegistrationOtp(request.getEmail(), request.getName(), hashedPassword);

        return ApiResponse.ok("OTP sent to " + request.getEmail() + ". Valid for 10 minutes.");
    }

    // Step 2: Verify OTP and create account
    public AuthResponse completeRegistration(OtpVerifyRequest request) {
        OtpRecord record = otpService.verifyOtp(
            request.getEmail(), request.getOtp(), OtpRecord.OtpType.REGISTRATION);

        if (userRepository.existsByEmail(request.getEmail())) {
            throw new RuntimeException("Account already exists. Please login.");
        }

        User user = User.builder()
            .name(record.getPendingName())
            .email(request.getEmail())
            .password(record.getPendingPassword())
            .role(User.Role.USER)
            .verified(true)
            .active(true)
            .build();

        user = userRepository.save(user);
        emailService.sendWelcomeEmail(user.getEmail(), user.getName());

        String token = jwtUtil.generateToken(user.getEmail(), user.getRole().name());
        log.info("New user registered: {}", user.getEmail());

        return AuthResponse.builder()
            .token(token)
            .name(user.getName())
            .email(user.getEmail())
            .role(user.getRole().name())
            .message("Registration successful! Welcome to MediVault.")
            .build();
    }

    // Login
    public AuthResponse login(LoginRequest request) {
        User user = userRepository.findByEmail(request.getEmail())
            .orElseThrow(() -> new RuntimeException("No account found with this email."));

        if (!user.isVerified()) {
            throw new RuntimeException("Account not verified. Please complete OTP verification.");
        }

        if (!user.isActive()) {
            throw new RuntimeException("Account is deactivated. Contact support.");
        }

        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new RuntimeException("Incorrect password. Please try again.");
        }

        String token = jwtUtil.generateToken(user.getEmail(), user.getRole().name());
        log.info("User logged in: {}", user.getEmail());

        return AuthResponse.builder()
            .token(token)
            .name(user.getName())
            .email(user.getEmail())
            .role(user.getRole().name())
            .message("Login successful!")
            .build();
    }

    // Forgot Password: Send OTP
    public ApiResponse forgotPassword(ForgotPasswordRequest request) {
        User user = userRepository.findByEmail(request.getEmail())
            .orElseThrow(() -> new RuntimeException("No account found with this email."));

        otpService.sendPasswordResetOtp(user.getEmail(), user.getName());
        return ApiResponse.ok("Password reset OTP sent to " + request.getEmail());
    }

    // Reset Password: Verify OTP + set new password
    public ApiResponse resetPassword(ResetPasswordRequest request) {
        otpService.verifyOtp(request.getEmail(), request.getOtp(), OtpRecord.OtpType.PASSWORD_RESET);

        User user = userRepository.findByEmail(request.getEmail())
            .orElseThrow(() -> new RuntimeException("User not found."));

        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);

        log.info("Password reset for: {}", user.getEmail());
        return ApiResponse.ok("Password reset successfully. Please login with your new password.");
    }

    // Resend OTP
    public ApiResponse resendOtp(String email) {
        User user = userRepository.findByEmail(email).orElse(null);
        String name = (user != null) ? user.getName() : "User";
        otpService.sendRegistrationOtp(email, name, user != null ? user.getPassword() : "");
        return ApiResponse.ok("OTP resent to " + email);
    }
}
