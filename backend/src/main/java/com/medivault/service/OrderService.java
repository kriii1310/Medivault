package com.medivault.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.medivault.dto.OrderRequest;
import com.medivault.model.Order;
import com.medivault.model.User;
import com.medivault.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
public class OrderService {

    private final OrderRepository orderRepository;
    private final EmailService    emailService;
    private final ObjectMapper    objectMapper;

    /* ── Place a new order ── */
    public Order placeOrder(User user, OrderRequest req) throws Exception {

        // Generate human-readable order ID
        String orderId = "MV" + (System.currentTimeMillis() % 1_000_000L);

        // Server-side price calculation (never trust client-side totals)
        double subtotal = 0;
        if (req.getItems() != null) {
            subtotal = req.getItems().stream()
                    .mapToDouble(i -> i.getUnitPrice() * i.getQty())
                    .sum();
        }
        double shipping = subtotal > 500 ? 0 : 50;
        double gst      = subtotal * 0.18;
        String method   = req.getPayment() != null ? req.getPayment().getMethod() : "cod";
        double codFee   = "cod".equalsIgnoreCase(method) && subtotal < 500 ? 10 : 0;
        double grand    = subtotal + shipping + gst + codFee;

        // Estimated delivery date
        int    days       = "cod".equalsIgnoreCase(method) ? 5 : 3;
        String estDelivery = LocalDate.now().plusDays(days)
                .format(DateTimeFormatter.ofPattern("EEEE, d MMMM yyyy"));

        // Serialize items list to JSON string for storage
        String itemsJson = objectMapper.writeValueAsString(req.getItems());

        OrderRequest.DeliveryDTO  d = req.getDelivery()  != null ? req.getDelivery()  : new OrderRequest.DeliveryDTO();
        OrderRequest.PaymentDTO   p = req.getPayment()   != null ? req.getPayment()   : new OrderRequest.PaymentDTO();

        Order order = Order.builder()
                .orderId(orderId)
                .user(user)
                .userEmail(user.getEmail())
                .itemsJson(itemsJson)
                // delivery
                .deliveryName(d.getName())
                .deliveryPhone(d.getPhone())
                .deliveryEmail(d.getEmail())
                .deliveryAddress(d.getAddress())
                .deliveryCity(d.getCity())
                .deliveryState(d.getState())
                .deliveryPincode(d.getPincode())
                // payment
                .paymentMethod(p.getMethod())
                .paymentUpiApp(p.getUpiApp())
                .paymentUpiId(p.getUpiId())
                .paymentBank(p.getBank())
                // pricing
                .subtotal(subtotal)
                .shipping(shipping)
                .gst(gst)
                .codFee(codFee)
                .grandTotal(grand)
                .status(Order.OrderStatus.CONFIRMED)
                .estimatedDelivery(estDelivery)
                .build();

        Order saved = orderRepository.save(order);
        log.info("Order {} placed by {}", orderId, user.getEmail());

        // Send confirmation email (async — won't block response)
        sendConfirmationAsync(user, saved, req);

        return saved;
    }

    /* ── Get all orders for user ── */
    public List<Order> getUserOrders(User user) {
        return orderRepository.findByUserOrderByPlacedAtDesc(user);
    }

    /* ── Get single order (owned by user) ── */
    public Order getOrderById(String orderId, User user) {
        return orderRepository.findByOrderId(orderId)
                .filter(o -> o.getUserEmail().equals(user.getEmail()))
                .orElseThrow(() -> new RuntimeException("Order not found"));
    }

    /* ── Cancel an order ── */
    public Order cancelOrder(String orderId, User user) {
        Order order = getOrderById(orderId, user);
        if (order.getStatus() == Order.OrderStatus.SHIPPED ||
                order.getStatus() == Order.OrderStatus.DELIVERED) {
            throw new RuntimeException("Cannot cancel a shipped or delivered order");
        }
        order.setStatus(Order.OrderStatus.CANCELLED);
        return orderRepository.save(order);
    }

    /* ── Async email ── */
    @Async
    public void sendConfirmationAsync(User user, Order order, OrderRequest req) {
        try {
            String subject = "✅ Order Confirmed – " + order.getOrderId() + " | MediVault";
            String body    = buildEmailHtml(user, order, req);
            emailService.sendHtmlEmail(user.getEmail(), subject, body);
        } catch (Exception e) {
            log.error("Email send failed for order {}: {}", order.getOrderId(), e.getMessage());
        }
    }

    /* ── HTML email builder ── */
    private String buildEmailHtml(User user, Order order, OrderRequest req) {
        StringBuilder itemRows = new StringBuilder();
        if (req.getItems() != null) {
            for (OrderRequest.ItemDTO item : req.getItems()) {
                itemRows.append(String.format(
                        "<tr><td style='padding:8px;border-bottom:1px solid #eee;'>%s</td>"
                                + "<td style='padding:8px;border-bottom:1px solid #eee;text-align:center;'>×%d</td>"
                                + "<td style='padding:8px;border-bottom:1px solid #eee;text-align:right;font-weight:700;color:#01497C;'>₹%.2f</td></tr>",
                        item.getProductName(), item.getQty(), item.getTotalPrice()
                ));
            }
        }

        String payLabel = switch ((order.getPaymentMethod() != null ? order.getPaymentMethod() : "cod").toLowerCase()) {
            case "upi"        -> "⚡ UPI – " + (order.getPaymentUpiApp() != null ? order.getPaymentUpiApp().toUpperCase() : "");
            case "cod"        -> "💵 Cash on Delivery";
            case "netbanking" -> "🏦 Net Banking – " + (order.getPaymentBank() != null ? order.getPaymentBank() : "");
            default           -> order.getPaymentMethod();
        };

        return """
            <div style="font-family:'Segoe UI',sans-serif;max-width:580px;margin:0 auto;background:#f8fafc;">
              <div style="background:linear-gradient(135deg,#012A4A,#01497C);padding:32px;text-align:center;border-radius:12px 12px 0 0;">
                <h1 style="color:white;font-size:22px;margin:0;">✅ Order Confirmed!</h1>
                <p style="color:rgba(255,255,255,0.8);margin:8px 0 0;">Thank you for shopping with MediVault</p>
              </div>
              <div style="background:white;padding:28px;border-radius:0 0 12px 12px;">
                <p>Hello <strong>%s</strong>,</p>
                <p style="color:#6B8FA8;">Your order is confirmed. Here's your summary:</p>
                <div style="background:#F0F8FF;border-radius:8px;padding:16px;margin:16px 0;text-align:center;">
                  <p style="color:#6B8FA8;font-size:12px;text-transform:uppercase;letter-spacing:2px;margin:0;">Order ID</p>
                  <h2 style="color:#01497C;font-size:24px;margin:6px 0;">#%s</h2>
                  <p style="color:#6B8FA8;font-size:13px;margin:0;">Est. Delivery: %s</p>
                </div>
                <table style="width:100%%;border-collapse:collapse;">
                  <thead><tr>
                    <th style="text-align:left;padding:8px;background:#F0F8FF;color:#01497C;font-size:12px;">Product</th>
                    <th style="padding:8px;background:#F0F8FF;color:#01497C;font-size:12px;">Qty</th>
                    <th style="text-align:right;padding:8px;background:#F0F8FF;color:#01497C;font-size:12px;">Price</th>
                  </tr></thead>
                  <tbody>%s</tbody>
                </table>
                <div style="border-top:2px solid #F0F8FF;padding-top:12px;margin-top:12px;">
                  <div style="display:flex;justify-content:space-between;margin:4px 0;font-size:14px;color:#6B8FA8;"><span>Subtotal</span><span>₹%.2f</span></div>
                  <div style="display:flex;justify-content:space-between;margin:4px 0;font-size:14px;color:#6B8FA8;"><span>Shipping</span><span>%s</span></div>
                  <div style="display:flex;justify-content:space-between;margin:4px 0;font-size:14px;color:#6B8FA8;"><span>GST (18%%)</span><span>₹%.2f</span></div>
                  <div style="display:flex;justify-content:space-between;font-weight:700;font-size:16px;color:#012A4A;border-top:2px solid #F0F8FF;padding-top:10px;margin-top:8px;"><span>Grand Total</span><span style="color:#01497C;">₹%.2f</span></div>
                </div>
                <div style="background:#F0F8FF;border-radius:8px;padding:14px;margin:16px 0;">
                  <p style="margin:0 0 6px;color:#012A4A;font-weight:700;font-size:13px;">🚚 Delivery Address</p>
                  <p style="margin:0;color:#2D4A6E;font-size:13px;line-height:1.6;">%s<br>%s, %s – %s</p>
                </div>
                <div style="background:#F0F8FF;border-radius:8px;padding:14px;margin-bottom:16px;">
                  <p style="margin:0 0 6px;color:#012A4A;font-weight:700;font-size:13px;">💳 Payment Method</p>
                  <p style="margin:0;color:#2D4A6E;font-size:13px;">%s</p>
                </div>
                <p style="color:#6B8FA8;font-size:12px;border-top:1px solid #F0F8FF;padding-top:16px;">
                  Questions? Email us at <a href="mailto:support@medivault.in" style="color:#01497C;">support@medivault.in</a><br>
                  © 2024 MediVault Pharma. All rights reserved.
                </p>
              </div>
            </div>
            """.formatted(
                user.getName(),
                order.getOrderId(),
                order.getEstimatedDelivery() != null ? order.getEstimatedDelivery() : "3-5 business days",
                itemRows.toString(),
                order.getSubtotal(),
                order.getShipping() == 0 ? "FREE 🎉" : "₹" + String.format("%.2f", order.getShipping()),
                order.getGst(),
                order.getGrandTotal(),
                order.getDeliveryAddress() != null ? order.getDeliveryAddress() : "",
                order.getDeliveryCity()    != null ? order.getDeliveryCity()    : "",
                order.getDeliveryState()   != null ? order.getDeliveryState()   : "",
                order.getDeliveryPincode() != null ? order.getDeliveryPincode() : "",
                payLabel
        );
    }
}