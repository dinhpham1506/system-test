package com.systemretail.product.dto;

import com.systemretail.product.entities.Product;
import lombok.Getter;
import org.springframework.data.domain.Page;

import java.util.ArrayList;
import java.util.List;

@Getter
public class ProductPageResponse {

    private final List<ProductResponse> items;
    private final int page;
    private final int size;
    private final long totalElements;
    private final int totalPages;

    public ProductPageResponse(
            List<ProductResponse> items,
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

    public static ProductPageResponse from(Page<Product> productPage) {
        List<ProductResponse> items = new ArrayList<>();
        for (Product product : productPage.getContent()) {
            items.add(ProductResponse.from(product));
        }

        return new ProductPageResponse(
                items,
                productPage.getNumber(),
                productPage.getSize(),
                productPage.getTotalElements(),
                productPage.getTotalPages()
        );
    }
}
