package com.medivault.dto;

import lombok.*;
import java.math.BigDecimal;

/**
 * DTO used by Admin to create or update a Product.
 * All fields correspond to the Product entity fields.
 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductRequest {

    private String name;
    private String description;
    private BigDecimal price;
    private BigDecimal oldPrice;   // nullable — original price before discount
    private String category;
    private String emoji;          // e.g. "💊"
    private String badge;          // e.g. "New", "Sale", "Popular"
    private String imageUrl;
    private int stock;
    private boolean featured;
}