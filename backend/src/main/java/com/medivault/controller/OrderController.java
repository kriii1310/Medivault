package com.medivault.controller;

import com.medivault.dto.ApiResponse;
import com.medivault.dto.OrderRequest;
import com.medivault.model.Order;
import com.medivault.model.User;
import com.medivault.service.OrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    /** POST /api/orders  —  Place a new order */
    @PostMapping
    public ResponseEntity<?> placeOrder(
            @AuthenticationPrincipal User user,
            @RequestBody OrderRequest request) {
        try {
            Order saved = orderService.placeOrder(user, request);
            return ResponseEntity.ok(ApiResponse.ok("Order placed successfully", saved));
        } catch (Exception e) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(e.getMessage()));
        }
    }

    /** GET /api/orders  —  All orders for the logged-in user */
    @GetMapping
    public ResponseEntity<List<Order>> getMyOrders(
            @AuthenticationPrincipal User user) {
        return ResponseEntity.ok(orderService.getUserOrders(user));
    }

    /** GET /api/orders/{orderId}  —  Single order detail */
    @GetMapping("/{orderId}")
    public ResponseEntity<?> getOrder(
            @AuthenticationPrincipal User user,
            @PathVariable String orderId) {
        try {
            Order order = orderService.getOrderById(orderId, user);
            return ResponseEntity.ok(order);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(e.getMessage()));
        }
    }

    /** PUT /api/orders/{orderId}/cancel  —  Cancel an order */
    @PutMapping("/{orderId}/cancel")
    public ResponseEntity<?> cancelOrder(
            @AuthenticationPrincipal User user,
            @PathVariable String orderId) {
        try {
            Order cancelled = orderService.cancelOrder(orderId, user);
            return ResponseEntity.ok(ApiResponse.ok("Order cancelled", cancelled));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(e.getMessage()));
        }
    }
}