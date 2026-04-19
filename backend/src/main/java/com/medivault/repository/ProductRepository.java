package com.medivault.repository;

import com.medivault.model.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long> {
    List<Product> findByActiveTrue();
    List<Product> findByCategoryIgnoreCaseAndActiveTrue(String category);
    List<Product> findByFeaturedTrueAndActiveTrue();
    List<Product> findByNameContainingIgnoreCaseAndActiveTrue(String name);
}
