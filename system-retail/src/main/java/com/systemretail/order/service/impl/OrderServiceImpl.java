package com.systemretail.order.service.impl;

import com.systemretail.common.AppException;
import com.systemretail.order.dto.CreateOrderRequest;
import com.systemretail.order.dto.OrderPageResponse;
import com.systemretail.order.dto.OrderResponse;
import com.systemretail.order.entities.Order;
import com.systemretail.order.entities.OrderItem;
import com.systemretail.order.enums.Status;
import com.systemretail.order.repository.OrderRepository;
import com.systemretail.order.service.OrderService;
import com.systemretail.product.entities.Product;
import com.systemretail.product.enums.ProductStatus;
import com.systemretail.product.repository.ProductRepository;
import com.systemretail.user.entity.User;
import com.systemretail.user.security.CustomUserDetails;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.Map;

@Service
public class OrderServiceImpl implements OrderService {

    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;

    public OrderServiceImpl(OrderRepository orderRepository, ProductRepository productRepository) {
        this.orderRepository = orderRepository;
        this.productRepository = productRepository;
    }

    @Override
    @Transactional
    public OrderResponse createOrder(CreateOrderRequest request) {
        User user = getCurrentUser();

        Map<Long, Integer> quantityByProduct = buildQuantityByProduct(request);
        Map<Long, Product> products = validateProductsAndStock(quantityByProduct);

        Order order = new Order();
        order.setUser(user);
        order.setStatus(Status.PENDING);
        order.setTotalAmount(BigDecimal.ZERO);

        BigDecimal totalAmount = BigDecimal.ZERO;

        for (CreateOrderRequest.OrderItemRequest itemRequest : request.getItems()) {
            Product product = products.get(itemRequest.getProductId());

            OrderItem orderItem = new OrderItem();
            orderItem.setOrder(order);
            orderItem.setProduct(product);
            orderItem.setQuantity(itemRequest.getQuantity());
            orderItem.setUnitPrice(product.getPrice());

            BigDecimal subtotal = product.getPrice()
                    .multiply(BigDecimal.valueOf(itemRequest.getQuantity()));
            totalAmount = totalAmount.add(subtotal);

            order.getItems().add(orderItem);
        }

        order.setTotalAmount(totalAmount);
        orderRepository.save(order);

        deductStock(products, quantityByProduct);

        return OrderResponse.from(order);
    }

    @Override
    @Transactional(readOnly = true)
    public OrderPageResponse getOrdersForAdmin(int page, int size, Long userId, Status status) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));

        Page<Order> orderPage;

        boolean hasUserId = userId != null;
        boolean hasStatus = status != null;

        if (hasUserId && hasStatus) {
            orderPage = orderRepository.findByUserIdAndStatus(userId, status, pageable);
        } else if (hasUserId) {
            orderPage = orderRepository.findByUserId(userId, pageable);
        } else if (hasStatus) {
            orderPage = orderRepository.findByStatus(status, pageable);
        } else {
            orderPage = orderRepository.findAll(pageable);
        }

        return OrderPageResponse.from(orderPage);
    }

    @Override
    @Transactional(readOnly = true)
    public OrderResponse getOrderByIdForAdmin(Long id) {
        Order order = findOrderById(id);
        return OrderResponse.from(order);
    }

    private Map<Long, Integer> buildQuantityByProduct(CreateOrderRequest request) {
        Map<Long, Integer> quantityByProduct = new HashMap<>();

        for (CreateOrderRequest.OrderItemRequest item : request.getItems()) {
            Long productId = item.getProductId();
            int currentQuantity = quantityByProduct.getOrDefault(productId, 0);
            quantityByProduct.put(productId, currentQuantity + item.getQuantity());
        }

        return quantityByProduct;
    }

    private Map<Long, Product> validateProductsAndStock(Map<Long, Integer> quantityByProduct) {
        Map<Long, Product> products = new HashMap<>();

        for (Map.Entry<Long, Integer> entry : quantityByProduct.entrySet()) {
            Long productId = entry.getKey();
            int requiredQuantity = entry.getValue();

            Product product = productRepository.findById(productId)
                    .orElseThrow(() -> AppException.notFound("Product not found"));

            if (product.getStatus() != ProductStatus.AVAILABLE) {
                throw AppException.badRequest("Product is not available: " + product.getName());
            }

            if (product.getStockQuantity() < requiredQuantity) {
                throw AppException.badRequest("Not enough stock for product: " + product.getName());
            }

            products.put(productId, product);
        }

        return products;
    }

    private void deductStock(Map<Long, Product> products, Map<Long, Integer> quantityByProduct) {
        for (Map.Entry<Long, Integer> entry : quantityByProduct.entrySet()) {
            Product product = products.get(entry.getKey());
            int newStock = product.getStockQuantity() - entry.getValue();
            product.setStockQuantity(newStock);

            if (newStock == 0) {
                product.setStatus(ProductStatus.OUT_OF_STOCK);
            }

            productRepository.save(product);
        }
    }

    private Order findOrderById(Long id) {
        return orderRepository.findById(id)
                .orElseThrow(() -> AppException.notFound("Order not found"));
    }

    private User getCurrentUser() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();

        if (!(principal instanceof CustomUserDetails customUserDetails)) {
            throw AppException.unauthorized("Unauthorized");
        }

        return customUserDetails.getUser();
    }
}
