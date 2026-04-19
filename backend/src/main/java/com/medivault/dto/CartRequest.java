package com.medivault.dto;
import jakarta.validation.constraints.*;
import lombok.*;

@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class CartRequest {
    @NotNull(message = "Product ID required")
    private Long productId;

    @Min(1)
    private int quantity = 1;
}
