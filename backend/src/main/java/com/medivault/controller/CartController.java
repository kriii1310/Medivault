package com.medivault.controller;

import com.medivault.dto.ApiResponse;
import com.medivault.dto.CartItemResponse;
import com.medivault.dto.CartRequest;
import com.medivault.model.User;
import com.medivault.service.CartService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/cart")
@RequiredArgsConstructor
public class CartController {

    private final CartService cartService;

    /**
     * Get user's cart items
     * GET /api/cart
     */
    @GetMapping
    public ResponseEntity<List<CartItemResponse>> getCart(
            @AuthenticationPrincipal User user) {
        return ResponseEntity.ok(cartService.getCart(user));
    }

    /**
     * Add item to cart
     * POST /api/cart
     */
    @PostMapping
    public ResponseEntity<?> addToCart(
            @AuthenticationPrincipal User user,
            @Valid @RequestBody CartRequest request) {
        try {
            CartItemResponse item = cartService.addToCart(user, request);
            return ResponseEntity.ok(ApiResponse.ok("Added to cart", item));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(ApiResponse.error(e.getMessage()));
        }
    }

    /**
     * Update item quantity
     * PUT /api/cart/{productId}
     */
    @PutMapping("/{productId}")
    public ResponseEntity<?> updateQuantity(
            @AuthenticationPrincipal User user,
            @PathVariable Long productId,
            @RequestBody Map<String, Integer> body) {
        try {
            int qty = body.getOrDefault("quantity", 1);
            CartItemResponse item = cartService.updateQuantity(user, productId, qty);
            if (item == null) {
                return ResponseEntity.ok(ApiResponse.ok("Item removed from cart"));
            }
            return ResponseEntity.ok(ApiResponse.ok("Quantity updated", item));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(ApiResponse.error(e.getMessage()));
        }
    }

    /**
     * Remove item from cart
     * DELETE /api/cart/{productId}
     */
    @DeleteMapping("/{productId}")
    public ResponseEntity<?> removeFromCart(
            @AuthenticationPrincipal User user,
            @PathVariable Long productId) {
        try {
            cartService.removeFromCart(user, productId);
            return ResponseEntity.ok(ApiResponse.ok("Item removed from cart"));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(ApiResponse.error(e.getMessage()));
        }
    }

    /**
     * Clear entire cart
     * DELETE /api/cart
     */
    @DeleteMapping
    public ResponseEntity<?> clearCart(@AuthenticationPrincipal User user) {
        cartService.clearCart(user);
        return ResponseEntity.ok(ApiResponse.ok("Cart cleared"));
    }
}
