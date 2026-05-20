import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/admin_product_repository.dart';
import '../models/product.dart';

class AdminProductProvider extends ChangeNotifier {
  AdminProductProvider(this._repository);

  final AdminProductRepository _repository;

  List<Product> _products = [];
  bool _loading = false;
  String? _error;
  String _searchQuery = '';
  int _page = 0;
  bool _hasMore = true;

  List<Product> get products => _products;
  bool get isLoading => _loading;
  String? get error => _error;
  String get searchQuery => _searchQuery;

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
      final result = await _repository.getProducts(
        page: _page,
        size: 20,
        name: _searchQuery.isEmpty ? null : _searchQuery,
      );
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
  }

  Future<Product?> fetchProduct(int id) async {
    try {
      return await _repository.getProduct(id);
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<bool> createProduct(ProductRequest request) async {
    return _mutate(() => _repository.createProduct(request));
  }

  Future<bool> updateProduct(int id, ProductRequest request) async {
    return _mutate(() => _repository.updateProduct(id, request));
  }

  Future<bool> deleteProduct(int id) async {
    final ok = await _mutate(() => _repository.deleteProduct(id));
    if (ok) {
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
    }
    return ok;
  }

  Future<bool> _mutate(Future<dynamic> Function() action) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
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
