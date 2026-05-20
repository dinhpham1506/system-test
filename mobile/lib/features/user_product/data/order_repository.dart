import '../../../core/network/api_client.dart';
import '../../admin_order/models/order.dart';

class OrderRepository {
  OrderRepository(this._client);

  final ApiClient _client;

  Future<Order> createOrder({
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/orders',
      data: {'items': items},
    );
    return Order.fromJson(response.data!);
  }
}
