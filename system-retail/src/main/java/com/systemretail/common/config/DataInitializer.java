package com.systemretail.common.config;

import com.systemretail.cart.entities.Cart;
import com.systemretail.order.entities.Order;
import com.systemretail.order.entities.OrderItem;
import com.systemretail.order.enums.Status;
import com.systemretail.order.repository.OrderRepository;
import com.systemretail.product.entities.Product;
import com.systemretail.product.enums.ProductStatus;
import com.systemretail.product.repository.ProductRepository;
import com.systemretail.user.entity.User;
import com.systemretail.user.enums.Role;
import com.systemretail.user.repository.UserRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;

/**
 * Tài khoản test sau khi chạy app (chỉ seed khi DB chưa có user):
 * - Admin: admin@test.com / admin123
 * - User:  user@test.com / user123
 */
@Component
public class DataInitializer implements CommandLineRunner {

    private final UserRepository userRepository;
    private final ProductRepository productRepository;
    private final OrderRepository orderRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${app.seed.enabled:true}")
    private boolean seedEnabled;

    public DataInitializer(
            UserRepository userRepository,
            ProductRepository productRepository,
            OrderRepository orderRepository,
            PasswordEncoder passwordEncoder
    ) {
        this.userRepository = userRepository;
        this.productRepository = productRepository;
        this.orderRepository = orderRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(String... args) {
        if (!seedEnabled) {
            return;
        }

        if (userRepository.count() > 0) {
            return;
        }

        User admin = createUser("Admin", "admin@test.com", "admin123", Role.ADMIN);
        User user = createUser("Test User", "user@test.com", "user123", Role.USER);

        userRepository.save(admin);
        userRepository.save(user);

        Product p1 = createProduct("Coca Cola 330ml", "Nuoc ngot", "15000", 100, ProductStatus.AVAILABLE);
        Product p2 = createProduct("Oishi Potato Chips", "Snack khoai tay", "12000", 50, ProductStatus.AVAILABLE);
        Product p3 = createProduct("Sandwich Thit Nguoi", "Banh mi sanwich", "25000", 30, ProductStatus.AVAILABLE);
        Product p4 = createProduct("Trung Ga Hop 2 qua", "Trung ga hop", "18000", 40, ProductStatus.AVAILABLE);
        Product p5 = createProduct("Mi ly Modern", "Mi an lien", "8000", 80, ProductStatus.AVAILABLE);
        Product p6 = createProduct("Nuoc suoi 500ml", "Nuoc suoi dong chai", "6000", 120, ProductStatus.AVAILABLE);
        Product p7 = createProduct("Khan giay hop", "Khan giay tien loi", "22000", 0, ProductStatus.OUT_OF_STOCK);
        Product p8 = createProduct("Kem que Matcha", "Kem oc que", "15000", 15, ProductStatus.AVAILABLE);

        productRepository.save(p1);
        productRepository.save(p2);
        productRepository.save(p3);
        productRepository.save(p4);
        productRepository.save(p5);
        productRepository.save(p6);
        productRepository.save(p7);
        productRepository.save(p8);

        createSampleOrder(user, p1, 2, p5, 3);
        createSampleOrder(user, p2, 1, p6, 2);
    }

    private User createUser(String name, String email, String rawPassword, Role role) {
        User user = new User();
        user.setName(name);
        user.setEmail(email);
        user.setPassword(passwordEncoder.encode(rawPassword));
        user.setRole(role);
        user.setStatus(com.systemretail.user.enums.Status.ACTIVE);

        Cart cart = new Cart();
        cart.setUser(user);
        user.setCart(cart);

        return user;
    }

    private Product createProduct(
            String name,
            String description,
            String price,
            int stock,
            ProductStatus status
    ) {
        Product product = new Product();
        product.setName(name);
        product.setDescription(description);
        product.setPrice(new BigDecimal(price));
        product.setStockQuantity(stock);
        product.setImageUrl(null);
        product.setStatus(status);
        return product;
    }

    private void createSampleOrder(User user, Product product1, int qty1, Product product2, int qty2) {
        Order order = new Order();
        order.setUser(user);
        order.setStatus(Status.PENDING);

        OrderItem item1 = new OrderItem();
        item1.setOrder(order);
        item1.setProduct(product1);
        item1.setQuantity(qty1);
        item1.setUnitPrice(product1.getPrice());

        OrderItem item2 = new OrderItem();
        item2.setOrder(order);
        item2.setProduct(product2);
        item2.setQuantity(qty2);
        item2.setUnitPrice(product2.getPrice());

        order.getItems().add(item1);
        order.getItems().add(item2);

        BigDecimal total = product1.getPrice().multiply(BigDecimal.valueOf(qty1))
                .add(product2.getPrice().multiply(BigDecimal.valueOf(qty2)));
        order.setTotalAmount(total);

        orderRepository.save(order);
    }
}
