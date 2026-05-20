enum ProductStatus {
  available('AVAILABLE'),
  outOfStock('OUT_OF_STOCK'),
  discontinued('DISCONTINUED'),
  archived('ARCHIVED');

  const ProductStatus(this.apiValue);
  final String apiValue;

  static ProductStatus fromApi(String value) {
    return ProductStatus.values.firstWhere(
      (s) => s.apiValue == value,
      orElse: () => ProductStatus.available,
    );
  }

  String get label {
    switch (this) {
      case ProductStatus.available:
        return 'Available';
      case ProductStatus.outOfStock:
        return 'Out of stock';
      case ProductStatus.discontinued:
        return 'Discontinued';
      case ProductStatus.archived:
        return 'Archived';
    }
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.stockQuantity,
    this.imageUrl,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final String? description;
  final double price;
  final int stockQuantity;
  final String? imageUrl;
  final ProductStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String?,
      price: _parseDouble(json['price']),
      stockQuantity: (json['stockQuantity'] as num).toInt(),
      imageUrl: json['imageUrl'] as String?,
      status: ProductStatus.fromApi(json['status'] as String),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toRequestJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'stockQuantity': stockQuantity,
      'imageUrl': imageUrl,
      'status': status.apiValue,
    };
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}

class ProductRequest {
  const ProductRequest({
    required this.name,
    this.description,
    required this.price,
    required this.stockQuantity,
    this.imageUrl,
    required this.status,
  });

  final String name;
  final String? description;
  final double price;
  final int stockQuantity;
  final String? imageUrl;
  final ProductStatus status;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'stockQuantity': stockQuantity,
      'imageUrl': imageUrl,
      'status': status.apiValue,
    };
  }
}
