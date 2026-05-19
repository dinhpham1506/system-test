package com.systemretail.order.dto;

import com.systemretail.order.entities.Order;
import lombok.Getter;
import org.springframework.data.domain.Page;

import java.util.ArrayList;
import java.util.List;

@Getter
public class OrderPageResponse {

    private final List<OrderResponse> items;
    private final int page;
    private final int size;
    private final long totalElements;
    private final int totalPages;

    public OrderPageResponse(
            List<OrderResponse> items,
            int page,
            int size,
            long totalElements,
            int totalPages
    ) {
        this.items = items;
        this.page = page;
        this.size = size;
        this.totalElements = totalElements;
        this.totalPages = totalPages;
    }

    public static OrderPageResponse from(Page<Order> orderPage) {
        List<OrderResponse> items = new ArrayList<>();
        for (Order order : orderPage.getContent()) {
            items.add(OrderResponse.from(order));
        }

        return new OrderPageResponse(
                items,
                orderPage.getNumber(),
                orderPage.getSize(),
                orderPage.getTotalElements(),
                orderPage.getTotalPages()
        );
    }
}
