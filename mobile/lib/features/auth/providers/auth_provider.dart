import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';
import '../models/auth_response.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository, this._client);

  final AuthRepository _repository;
  final ApiClient _client;

  ApiClient get apiClient => _client;

  static const _tokenKey = 'access_token';
  static const _roleKey = 'user_role';
  static const _nameKey = 'user_name';
  static const _emailKey = 'user_email';

  AuthResponse? _session;
  bool _loading = false;
  String? _error;
  bool _initialized = false;

  AuthResponse? get session => _session;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _session != null;
  bool get isAdmin => _session?.isAdmin ?? false;
  bool get isInitialized => _initialized;

  void scheduleInit() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      init();
    });
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token != null && token.isNotEmpty) {
      _session = AuthResponse(
        accessToken: token,
        tokenType: 'Bearer',
        userId: 0,
        name: prefs.getString(_nameKey) ?? '',
        email: prefs.getString(_emailKey) ?? '',
        role: prefs.getString(_roleKey) ?? 'USER',
      );
      _client.setToken(token);
    }
    _initialized = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    return _authenticate(() => _repository.login(email: email, password: password));
  }

  Future<bool> register(String name, String email, String password) async {
    return _authenticate(
      () => _repository.register(name: name, email: email, password: password),
    );
  }

  Future<bool> _authenticate(Future<AuthResponse> Function() action) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await action();
      await _persistSession(response);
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

  Future<void> _persistSession(AuthResponse response) async {
    _session = response;
    _client.setToken(response.accessToken);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, response.accessToken);
    await prefs.setString(_roleKey, response.role);
    await prefs.setString(_nameKey, response.name);
    await prefs.setString(_emailKey, response.email);
  }

  Future<void> logout() async {
    _session = null;
    _client.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_emailKey);
    notifyListeners();
  }
}
