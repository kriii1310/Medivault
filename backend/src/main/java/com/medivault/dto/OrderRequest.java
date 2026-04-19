package com.medivault.dto;

import lombok.*;
import java.util.List;

@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class OrderRequest {

    private List<ItemDTO>   items;
    private DeliveryDTO     delivery;
    private PaymentDTO      payment;
    private PricingDTO      pricing;  // for reference only; server recalculates

    /* ── Item ── */
    @Getter @Setter @NoArgsConstructor @AllArgsConstructor
    public static class ItemDTO {
        private String productId;
        private String productName;
        private int    qty;
        private double unitPrice;
        private double totalPrice;
    }

    /* ── Delivery ── */
    @Getter @Setter @NoArgsConstructor @AllArgsConstructor
    public static class DeliveryDTO {
        private String name;
        private String phone;
        private String email;
        private String address;
        private String city;
        private String state;
        private String pincode;
    }

    /* ── Payment ── */
    @Getter @Setter @NoArgsConstructor @AllArgsConstructor
    public static class PaymentDTO {
        private String method;    // upi | cod | netbanking
        private String upiApp;    // gpay | phonepe | paytm | bhim
        private String upiId;
        private String bank;
    }

    /* ── Pricing (client-provided, ignored server-side) ── */
    @Getter @Setter @NoArgsConstructor @AllArgsConstructor
    public static class PricingDTO {
        private double subtotal;
        private double shipping;
        private double gst;
        private double codFee;
        private double grandTotal;
    }
}