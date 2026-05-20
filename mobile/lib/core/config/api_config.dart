import 'dart:io';

class ApiConfig {
  static const int port = 8081;

  static String get baseUrl {
    return 'http://192.168.2.230:$port';
  }
}
