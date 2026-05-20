import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../admin_product/models/product.dart';
import '../data/order_repository.dart';
import '../data/user_product_repository.dart';
import '../models/cart_item.dart';
import '../../admin_order/models/order.dart';

class UserProductProvider extends ChangeNotifier {
  UserProductProvider(this._productRepository, this._orderRepository);

  final UserProductRepository _productRepository;
  final OrderRepository _orderRepository;

  List<Product> _products = [];
  final Map<int, CartItem> _cart = {};
  bool _loading = false;
  String? _error;
  String _searchQuery = '';
  int _page = 0;
  bool _hasMore = true;
  Order? _lastOrder;

  List<Product> get products {
    if (_searchQuery.isEmpty) return _products;
    final q = _searchQuery.toLowerCase();
    return _products
        .where((p) => p.name.toLowerCase().contains(q))
        .toList();
  }

  List<CartItem> get cartItems => _cart.values.toList();
  int get cartCount => _cart.values.fold(0, (sum, i) => sum + i.quantity);
  double get cartTotal =>
      _cart.values.fold(0.0, (sum, i) => sum + i.subtotal);
  bool get isLoading => _loading;
  String? get error => _error;
  Order? get lastOrder => _lastOrder;

  Future<void> loadProducts({bool refresh = false}) async {
    if (_loading) return;
    if (refresh) {
      _page = 0;
      _hasMore = true;
      _products = [];
    }
    if (!_hasMore && !refresh) return;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _productRepository.getProducts(page: _page, size: 20);
      if (refresh || _page == 0) {
        _products = result.items;
      } else {
        _products = [..._products, ...result.items];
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

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void addToCart(Product product) {
    final existing = _cart[product.id];
    if (existing != null) {
      if (existing.quantity < product.stockQuantity) {
        _cart[product.id] = existing.copyWith(quantity: existing.quantity + 1);
      }
    } else {
      _cart[product.id] = CartItem(product: product, quantity: 1);
    }
    notifyListeners();
  }

  void removeFromCart(int productId) {
    final existing = _cart[productId];
    if (existing == null) return;
    if (existing.quantity > 1) {
      _cart[productId] = existing.copyWith(quantity: existing.quantity - 1);
    } else {
      _cart.remove(productId);
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<bool> placeOrder() async {
    if (_cart.isEmpty) return false;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final items = _cart.values
          .map((c) => {
                'productId': c.product.id,
                'quantity': c.quantity,
              })
          .toList();
      _lastOrder = await _orderRepository.createOrder(items: items);
      clearCart();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
