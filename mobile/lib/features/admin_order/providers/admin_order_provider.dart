import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/admin_order_repository.dart';
import '../models/order.dart';

class AdminOrderProvider extends ChangeNotifier {
  AdminOrderProvider(this._repository);

  final AdminOrderRepository _repository;

  List<Order> _orders = [];
  bool _loading = false;
  String? _error;
  int _page = 0;
  bool _hasMore = true;

  List<Order> get orders => _orders;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> loadOrders({bool refresh = false}) async {
    if (_loading) return;
    if (refresh) {
      _page = 0;
      _hasMore = true;
      _orders = [];
    }
    if (!_hasMore && !refresh) return;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.getOrders(page: _page, size: 20);
      if (refresh || _page == 0) {
        _orders = result.items;
      } else {
        _orders = [..._orders, ...result.items];
      }
      _hasMore = _page + 1 < result.totalPages;
      _page++;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Order?> fetchOrder(int id) async {
    try {
      return await _repository.getOrder(id);
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    }
  }
}
