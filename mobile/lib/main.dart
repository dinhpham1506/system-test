import 'package:flutter/material.dart';

import 'app.dart';
import 'core/network/api_client.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(RetailApp(apiClient: ApiClient()));
}
