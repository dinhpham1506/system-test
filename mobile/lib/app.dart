import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/admin_order/data/admin_order_repository.dart';
import 'features/admin_order/providers/admin_order_provider.dart';
import 'features/admin_product/data/admin_product_repository.dart';
import 'features/admin_product/providers/admin_product_provider.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/user_product/data/order_repository.dart';
import 'features/user_product/data/user_product_repository.dart';
import 'features/user_product/providers/user_product_provider.dart';

class RetailApp extends StatelessWidget {
  const RetailApp({super.key, required this.apiClient});

  final ApiClient apiClient;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(
        AuthRepository(apiClient),
        apiClient,
      )..scheduleInit(),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (context) => AdminProductProvider(
              AdminProductRepository(context.read<AuthProvider>().apiClient),
            ),
            lazy: true,
          ),
          ChangeNotifierProvider(
            create: (context) => UserProductProvider(
              UserProductRepository(context.read<AuthProvider>().apiClient),
              OrderRepository(context.read<AuthProvider>().apiClient),
            ),
            lazy: true,
          ),
          ChangeNotifierProvider(
            create: (context) => AdminOrderProvider(
              AdminOrderRepository(context.read<AuthProvider>().apiClient),
            ),
            lazy: true,
          ),
        ],
        child: MaterialApp(
          title: 'Retail app',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const _RootRouter(),
        ),
      ),
    );
  }
}

class _RootRouter extends StatelessWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context) {
    return Selector<AuthProvider, bool>(
      selector: (_, auth) => auth.isAuthenticated,
      builder: (context, isAuthenticated, _) {
        if (isAuthenticated) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
