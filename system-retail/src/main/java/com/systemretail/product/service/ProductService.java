package com.systemretail.product.service;

import com.systemretail.product.dto.ProductPageResponse;
import com.systemretail.product.dto.ProductRequest;
import com.systemretail.product.dto.ProductResponse;
import com.systemretail.product.enums.ProductStatus;

public interface ProductService {

    ProductPageResponse getAvailableProducts(int page, int size);

    ProductPageResponse getProducts(int page, int size, String name, ProductStatus status);

    ProductResponse getProductById(Long id);

    ProductResponse createProduct(ProductRequest request);

    ProductResponse updateProduct(Long id, ProductRequest request);

    void deleteProduct(Long id);
}
