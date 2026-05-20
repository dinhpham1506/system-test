import '../../../core/models/page_response.dart';
import '../../../core/network/api_client.dart';
import '../../admin_product/models/product.dart';

class UserProductRepository {
  UserProductRepository(this._client);

  final ApiClient _client;

  Future<PageResponse<Product>> getProducts({
    int page = 0,
    int size = 20,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/api/products',
      queryParameters: {'page': page, 'size': size},
    );
    return PageResponse.fromJson(response.data!, Product.fromJson);
  }
}
