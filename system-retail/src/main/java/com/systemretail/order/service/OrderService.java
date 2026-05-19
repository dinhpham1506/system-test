package com.systemretail.order.service;

import com.systemretail.order.dto.CreateOrderRequest;
import com.systemretail.order.dto.OrderPageResponse;
import com.systemretail.order.dto.OrderResponse;
import com.systemretail.order.enums.Status;

public interface OrderService {

    OrderResponse createOrder(CreateOrderRequest request);

    OrderPageResponse getOrdersForAdmin(int page, int size, Long userId, Status status);

    OrderResponse getOrderByIdForAdmin(Long id);
}
