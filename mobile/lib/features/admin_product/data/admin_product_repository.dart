import '../../../core/models/page_response.dart';
import '../../../core/network/api_client.dart';
import '../models/product.dart';

class AdminProductRepository {
  AdminProductRepository(this._client);

  final ApiClient _client;

  Future<PageResponse<Product>> getProducts({
    int page = 0,
    int size = 20,
    String? name,
    ProductStatus? status,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/api/admin/products',
      queryParameters: {
        'page': page,
        'size': size,
        if (name != null && name.isNotEmpty) 'name': name,
        if (status != null) 'status': status.apiValue,
      },
    );
    return PageResponse.fromJson(response.data!, Product.fromJson);
  }

  Future<Product> getProduct(int id) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/api/admin/products/$id',
    );
    return Product.fromJson(response.data!);
  }

  Future<Product> createProduct(ProductRequest request) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/admin/products',
      data: request.toJson(),
    );
    return Product.fromJson(response.data!);
  }

  Future<Product> updateProduct(int id, ProductRequest request) async {
    final response = await _client.put<Map<String, dynamic>>(
      '/api/admin/products/$id',
      data: request.toJson(),
    );
    return Product.fromJson(response.data!);
  }

  Future<void> deleteProduct(int id) async {
    await _client.delete('/api/admin/products/$id');
  }
}
