import '../../../core/models/page_response.dart';
import '../../../core/network/api_client.dart';
import '../models/order.dart';

class AdminOrderRepository {
  AdminOrderRepository(this._client);

  final ApiClient _client;

  Future<PageResponse<Order>> getOrders({
    int page = 0,
    int size = 20,
    OrderStatus? status,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/api/admin/orders',
      queryParameters: {
        'page': page,
        'size': size,
        if (status != null) 'status': status.apiValue,
      },
    );
    return PageResponse.fromJson(response.data!, Order.fromJson);
  }

  Future<Order> getOrder(int id) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/api/admin/orders/$id',
    );
    return Order.fromJson(response.data!);
  }
}
