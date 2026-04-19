package com.medivault.dto;
import lombok.*;

@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class CartItemResponse {
    private Long id;
    private Long productId;
    private String productName;
    private String emoji;
    private String category;
    private double price;
    private int quantity;
    private double subtotal;
}
