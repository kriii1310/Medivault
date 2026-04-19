package com.medivault.service;

import com.medivault.model.OtpRecord;
import com.medivault.repository.OtpRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import java.security.SecureRandom;
import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
@Slf4j
public class OtpService {

    private final OtpRepository otpRepository;
    private final EmailService emailService;

    @Value("${otp.expiry.minutes:10}")
    private int otpExpiryMinutes;

    private static final SecureRandom RANDOM = new SecureRandom();

    public void sendRegistrationOtp(String email, String name, String pendingPassword) {
        String otp = generateOtp();

        // Invalidate old OTPs
        otpRepository.markAllUsedByEmailAndType(email, OtpRecord.OtpType.REGISTRATION);

        // Save new OTP record
        OtpRecord record = OtpRecord.builder()
            .email(email)
            .otp(otp)
            .type(OtpRecord.OtpType.REGISTRATION)
            .pendingName(name)
            .pendingPassword(pendingPassword)
            .expiresAt(LocalDateTime.now().plusMinutes(otpExpiryMinutes))
            .used(false)
            .build();

        otpRepository.save(record);
        emailService.sendOtpEmail(email, name, otp, "REGISTRATION");
        log.info("Registration OTP sent to: {}", email);
    }

    public void sendPasswordResetOtp(String email, String name) {
        String otp = generateOtp();

        otpRepository.markAllUsedByEmailAndType(email, OtpRecord.OtpType.PASSWORD_RESET);

        OtpRecord record = OtpRecord.builder()
            .email(email)
            .otp(otp)
            .type(OtpRecord.OtpType.PASSWORD_RESET)
            .expiresAt(LocalDateTime.now().plusMinutes(otpExpiryMinutes))
            .used(false)
            .build();

        otpRepository.save(record);
        emailService.sendOtpEmail(email, name, otp, "PASSWORD_RESET");
    }

    public OtpRecord verifyOtp(String email, String otp, OtpRecord.OtpType type) {
        OtpRecord record = otpRepository
            .findTopByEmailAndTypeAndUsedFalseOrderByCreatedAtDesc(email, type)
            .orElseThrow(() -> new RuntimeException("No OTP found. Please request a new one."));

        if (record.isExpired()) {
            throw new RuntimeException("OTP has expired. Please request a new one.");
        }

        if (!record.getOtp().equals(otp)) {
            throw new RuntimeException("Invalid OTP. Please try again.");
        }

        record.setUsed(true);
        otpRepository.save(record);
        return record;
    }

    private String generateOtp() {
        return String.format("%06d", RANDOM.nextInt(1000000));
    }

    // Clean up expired OTPs every hour
    @Scheduled(fixedRate = 3600000)
    public void cleanExpiredOtps() {
        otpRepository.deleteByExpiresAtBefore(LocalDateTime.now());
        log.debug("Cleaned expired OTP records");
    }
}
