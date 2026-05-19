package com.systemretail.product.service.impl;

import com.systemretail.common.AppException;
import com.systemretail.product.dto.ProductPageResponse;
import com.systemretail.product.dto.ProductRequest;
import com.systemretail.product.dto.ProductResponse;
import com.systemretail.product.entities.Product;
import com.systemretail.product.enums.ProductStatus;
import com.systemretail.product.repository.ProductRepository;
import com.systemretail.product.service.ProductService;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ProductServiceImpl implements ProductService {

    private final ProductRepository productRepository;

    public ProductServiceImpl(ProductRepository productRepository) {
        this.productRepository = productRepository;
    }

    @Override
    public ProductPageResponse getAvailableProducts(int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        Page<Product> productPage = productRepository.findByStatus(ProductStatus.AVAILABLE, pageable);
        return ProductPageResponse.from(productPage);
    }

    @Override
    public ProductPageResponse getProducts(int page, int size, String name, ProductStatus status) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));

        Page<Product> productPage;

        boolean hasName = name != null && !name.isBlank();
        boolean hasStatus = status != null;

        if (hasName && hasStatus) {
            productPage = productRepository.findByNameContainingIgnoreCaseAndStatus(name, status, pageable);
        } else if (hasName) {
            productPage = productRepository.findByNameContainingIgnoreCase(name, pageable);
        } else if (hasStatus) {
            productPage = productRepository.findByStatus(status, pageable);
        } else {
            productPage = productRepository.findAll(pageable);
        }

        return ProductPageResponse.from(productPage);
    }

    @Override
    public ProductResponse getProductById(Long id) {
        Product product = findProductById(id);
        return ProductResponse.from(product);
    }

    @Override
    @Transactional
    public ProductResponse createProduct(ProductRequest request) {
        Product product = new Product();
        applyRequestToProduct(request, product);

        productRepository.save(product);

        return ProductResponse.from(product);
    }

    @Override
    @Transactional
    public ProductResponse updateProduct(Long id, ProductRequest request) {
        Product product = findProductById(id);
        applyRequestToProduct(request, product);

        productRepository.save(product);

        return ProductResponse.from(product);
    }

    @Override
    @Transactional
    public void deleteProduct(Long id) {
        Product product = findProductById(id);
        productRepository.delete(product);
    }

    private Product findProductById(Long id) {
        return productRepository.findById(id)
                .orElseThrow(() -> AppException.notFound("Product not found"));
    }

    private void applyRequestToProduct(ProductRequest request, Product product) {
        product.setName(request.getName());
        product.setDescription(request.getDescription());
        product.setPrice(request.getPrice());
        product.setStockQuantity(request.getStockQuantity());
        product.setImageUrl(request.getImageUrl());
        product.setStatus(request.getStatus());
    }
}
