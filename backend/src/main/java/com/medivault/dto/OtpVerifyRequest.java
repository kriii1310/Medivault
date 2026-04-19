package com.medivault.dto;

import jakarta.validation.constraints.*;
import lombok.*;

@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class OtpVerifyRequest {
    @NotBlank @Email
    private String email;

    @NotBlank @Size(min = 6, max = 6, message = "OTP must be 6 digits")
    private String otp;
}
