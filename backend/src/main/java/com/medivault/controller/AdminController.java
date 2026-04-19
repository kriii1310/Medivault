package com.medivault.controller;

import com.medivault.dto.ApiResponse;
import com.medivault.model.Product;
import com.medivault.model.User;
import com.medivault.service.AdminService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
public class AdminController {

    private final AdminService adminService;

    // ===== DASHBOARD =====

    /** GET /api/admin/dashboard - Summary stats */
    @GetMapping("/dashboard")
    public ResponseEntity<Map<String, Object>> getDashboard() {
        return ResponseEntity.ok(adminService.getDashboardStats());
    }

    // ===== USERS =====

    /** GET /api/admin/users - All users */
    @GetMapping("/users")
    public ResponseEntity<List<User>> getAllUsers() {
        return ResponseEntity.ok(adminService.getAllUsers());
    }

    /** PUT /api/admin/users/{id}/toggle-active - Activate/deactivate user */
    @PutMapping("/users/{id}/toggle-active")
    public ResponseEntity<ApiResponse> toggleUserActive(@PathVariable Long id) {
        return ResponseEntity.ok(adminService.toggleUserActive(id));
    }

    /** DELETE /api/admin/users/{id} - Delete user */
    @DeleteMapping("/users/{id}")
    public ResponseEntity<ApiResponse> deleteUser(@PathVariable Long id) {
        return ResponseEntity.ok(adminService.deleteUser(id));
    }

    // ===== PRODUCTS =====

    /** GET /api/admin/products - All products (including inactive) */
    @GetMapping("/products")
    public ResponseEntity<List<Product>> getAllProducts() {
        return ResponseEntity.ok(adminService.getAllProductsAdmin());
    }

    /** POST /api/admin/products - Add new product */
    @PostMapping("/products")
    public ResponseEntity<Product> addProduct(@RequestBody Product product) {
        return ResponseEntity.ok(adminService.addProduct(product));
    }

    /** PUT /api/admin/products/{id} - Update product */
    @PutMapping("/products/{id}")
    public ResponseEntity<Product> updateProduct(
            @PathVariable Long id,
            @RequestBody Product product) {
        return ResponseEntity.ok(adminService.updateProduct(id, product));
    }

    /** DELETE /api/admin/products/{id} - Delete product */
    @DeleteMapping("/products/{id}")
    public ResponseEntity<ApiResponse> deleteProduct(@PathVariable Long id) {
        return ResponseEntity.ok(adminService.deleteProduct(id));
    }

    /** PUT /api/admin/products/{id}/toggle-active - Toggle product visibility */
    @PutMapping("/products/{id}/toggle-active")
    public ResponseEntity<ApiResponse> toggleProductActive(@PathVariable Long id) {
        return ResponseEntity.ok(adminService.toggleProductActive(id));
    }
}