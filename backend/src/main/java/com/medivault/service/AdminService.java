package com.medivault.service;

import com.medivault.dto.ApiResponse;
import com.medivault.model.Product;
import com.medivault.model.User;
import com.medivault.repository.CartItemRepository;
import com.medivault.repository.ProductRepository;
import com.medivault.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Slf4j
public class AdminService {

    private final UserRepository userRepository;
    private final ProductRepository productRepository;
    private final CartItemRepository cartItemRepository;

    // ===== DASHBOARD =====

    public Map<String, Object> getDashboardStats() {
        Map<String, Object> stats = new HashMap<>();

        long totalUsers    = userRepository.count();
        long totalProducts = productRepository.count();
        long activeProducts = productRepository.findAll().stream()
                .filter(Product::isActive).count();
        long adminCount = userRepository.findAll().stream()
                .filter(u -> u.getRole() == User.Role.ADMIN).count();

        // Revenue estimate from products (stock * price sum)
        BigDecimal totalStockValue = productRepository.findAll().stream()
                .filter(Product::isActive)
                .map(p -> p.getPrice().multiply(BigDecimal.valueOf(p.getStock())))
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        stats.put("totalUsers",      totalUsers);
        stats.put("totalProducts",   totalProducts);
        stats.put("activeProducts",  activeProducts);
        stats.put("adminCount",      adminCount);
        stats.put("totalStockValue", totalStockValue);

        log.info("Admin dashboard stats fetched");
        return stats;
    }

    // ===== USERS =====

    public List<User> getAllUsers() {
        List<User> users = userRepository.findAll();
        // Clear passwords before sending to frontend (security)
        users.forEach(u -> u.setPassword(null));
        return users;
    }

    public ApiResponse toggleUserActive(Long id) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("User not found"));

        if (user.getRole() == User.Role.ADMIN) {
            throw new RuntimeException("Cannot deactivate an admin account");
        }

        user.setActive(!user.isActive());
        userRepository.save(user);

        String status = user.isActive() ? "activated" : "deactivated";
        log.info("User {} {} by admin", user.getEmail(), status);
        return ApiResponse.ok("User " + status + " successfully");
    }

    public ApiResponse deleteUser(Long id) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("User not found"));

        if (user.getRole() == User.Role.ADMIN) {
            throw new RuntimeException("Cannot delete an admin account");
        }

        userRepository.delete(user);
        log.info("User {} deleted by admin", user.getEmail());
        return ApiResponse.ok("User deleted successfully");
    }

    // ===== PRODUCTS =====

    public List<Product> getAllProductsAdmin() {
        return productRepository.findAll();
    }

    public Product addProduct(Product product) {
        product.setId(null); // ensure auto-generate
        if (product.getStock() < 0) product.setStock(0);
        Product saved = productRepository.save(product);
        log.info("Admin added product: {}", saved.getName());
        return saved;
    }

    public Product updateProduct(Long id, Product updated) {
        Product existing = productRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Product not found"));

        existing.setName(updated.getName());
        existing.setDescription(updated.getDescription());
        existing.setPrice(updated.getPrice());
        existing.setOldPrice(updated.getOldPrice());
        existing.setCategory(updated.getCategory());
        existing.setEmoji(updated.getEmoji());
        existing.setBadge(updated.getBadge());
        existing.setImageUrl(updated.getImageUrl());
        existing.setStock(updated.getStock());
        existing.setFeatured(updated.isFeatured());
        existing.setActive(updated.isActive());

        Product saved = productRepository.save(existing);
        log.info("Admin updated product: {}", saved.getName());
        return saved;
    }

    public ApiResponse deleteProduct(Long id) {
        Product product = productRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Product not found"));

        // Remove from all carts first
        productRepository.delete(product);
        log.info("Admin deleted product: {}", product.getName());
        return ApiResponse.ok("Product deleted successfully");
    }

    public ApiResponse toggleProductActive(Long id) {
        Product product = productRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Product not found"));

        product.setActive(!product.isActive());
        productRepository.save(product);

        String status = product.isActive() ? "activated" : "deactivated";
        log.info("Product '{}' {} by admin", product.getName(), status);
        return ApiResponse.ok("Product " + status + " successfully");
    }
}