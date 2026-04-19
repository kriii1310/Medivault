package com.medivault.model;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "orders")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Order {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    /** Human-readable order ID e.g. MV847263 */
    @Column(name = "order_id", unique = true)
    private String orderId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    @Column(name = "user_email")
    private String userEmail;

    /** JSON-serialised list of items stored as TEXT */
    @Column(columnDefinition = "TEXT")
    private String itemsJson;

    /* ── Delivery fields ── */
    @Column(name = "delivery_name")
    private String deliveryName;

    @Column(name = "delivery_phone")
    private String deliveryPhone;

    @Column(name = "delivery_email")
    private String deliveryEmail;

    @Column(name = "delivery_address", columnDefinition = "TEXT")
    private String deliveryAddress;

    @Column(name = "delivery_city")
    private String deliveryCity;

    @Column(name = "delivery_state")
    private String deliveryState;

    @Column(name = "delivery_pincode")
    private String deliveryPincode;

    /* ── Payment fields ── */
    @Column(name = "payment_method")
    private String paymentMethod;   // upi | cod | netbanking

    @Column(name = "payment_upi_app")
    private String paymentUpiApp;   // gpay | phonepe | paytm | bhim

    @Column(name = "payment_upi_id")
    private String paymentUpiId;

    @Column(name = "payment_bank")
    private String paymentBank;

    /* ── Pricing fields ── */
    private Double subtotal;
    private Double shipping;
    private Double gst;

    @Column(name = "cod_fee")
    private Double codFee;

    @Column(name = "grand_total")
    private Double grandTotal;

    /* ── Status ── */
    @Enumerated(EnumType.STRING)
    @Builder.Default
    private OrderStatus status = OrderStatus.CONFIRMED;

    @Column(name = "estimated_delivery")
    private String estimatedDelivery;

    @Column(name = "placed_at")
    private LocalDateTime placedAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @PrePersist
    protected void onCreate() {
        placedAt  = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    public enum OrderStatus {
        CONFIRMED, PROCESSING, SHIPPED, DELIVERED, CANCELLED
    }
}