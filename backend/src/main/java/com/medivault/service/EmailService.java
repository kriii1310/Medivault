package com.medivault.service;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

@Slf4j
@Service
@RequiredArgsConstructor
public class EmailService {

    private final JavaMailSender mailSender;

    // ✅ 2 args - simple version
    public void sendOtpEmail(String toEmail, String otp) {
        sendOtpEmail(toEmail, "User", otp, "REGISTRATION");
    }

    // ✅ 4 args - called from OtpService (fixes the error)
    public void sendOtpEmail(String toEmail, String name, String otp, String type) {
        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");

            helper.setFrom("nileshghanghar623@gmail.com");
            helper.setTo(toEmail);
            helper.setSubject("MediVault - Your OTP Verification Code");
            helper.setText(
                    "<div style='font-family:Arial,sans-serif;padding:20px;'>" +
                            "<h2 style='color:#2196F3;'>MediVault OTP Verification</h2>" +
                            "<p>Dear <strong>" + name + "</strong>,</p>" +
                            "<p>Your <strong>" + type + "</strong> OTP code is:</p>" +
                            "<h1 style='color:#2196F3;letter-spacing:8px;'>" + otp + "</h1>" +
                            "<p>This OTP is valid for <strong>10 minutes</strong>.</p>" +
                            "<p style='color:red;'>Do not share this OTP with anyone.</p>" +
                            "<br><p>Regards,<br><strong>MediVault Team</strong></p>" +
                            "</div>",
                    true
            );

            mailSender.send(message);
            log.info("✅ OTP email sent to: {}", toEmail);

        } catch (MessagingException e) {
            log.error("❌ Failed to send OTP email to {}: {}", toEmail, e.getMessage());
            throw new RuntimeException("Failed to send OTP email: " + e.getMessage());
        }
    }

    // ✅ Welcome email
    public void sendWelcomeEmail(String toEmail, String name) {
        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");

            helper.setFrom("nileshghanghar623@gmail.com");
            helper.setTo(toEmail);
            helper.setSubject("Welcome to MediVault! 🎉");
            helper.setText(
                    "<div style='font-family:Arial,sans-serif;padding:20px;'>" +
                            "<h2 style='color:#2196F3;'>Welcome to MediVault!</h2>" +
                            "<p>Dear <strong>" + name + "</strong>,</p>" +
                            "<p>Your account has been successfully created.</p>" +
                            "<p>Thank you for joining MediVault — Your Trusted Pharma Partner.</p>" +
                            "<br><p>Regards,<br><strong>MediVault Team</strong></p>" +
                            "</div>",
                    true
            );

            mailSender.send(message);
            log.info("✅ Welcome email sent to: {}", toEmail);

        } catch (MessagingException e) {
            log.error("❌ Failed to send welcome email to {}: {}", toEmail, e.getMessage());
            // Don't throw — welcome email failure shouldn't break registration
        }
    }
    // ─────────────────────────────────────────────────────────────────────
    // ADD THIS METHOD to your existing EmailService.java
    // Paste it INSIDE the class, just before the last closing  }
    // ─────────────────────────────────────────────────────────────────────

    public void sendHtmlEmail(String toEmail, String subject, String htmlBody) {
        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
            helper.setFrom("nileshghanghar623@gmail.com");   // ← your Gmail here
            helper.setTo(toEmail);
            helper.setSubject(subject);
            helper.setText(htmlBody, true);                  // true = HTML mode
            mailSender.send(message);
            log.info("Order confirmation email sent to {}", toEmail);
        } catch (MessagingException e) {
            log.error("Failed to send email to {}: {}", toEmail, e.getMessage());
            // Never rethrow — email failure must not crash the order
        }
    }
}