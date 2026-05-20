import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../../core/widgets/order_status_indicator.dart';
import '../models/order.dart';
import '../providers/admin_order_provider.dart';
import 'admin_order_detail_screen.dart';

class AdminOrderListScreen extends StatefulWidget {
  const AdminOrderListScreen({super.key});

  @override
  State<AdminOrderListScreen> createState() => _AdminOrderListScreenState();
}

class _AdminOrderListScreenState extends State<AdminOrderListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminOrderProvider>().loadOrders(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminOrderProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: LoadingOverlay(
        loading: provider.isLoading && provider.orders.isEmpty,
        child: Column(
          children: [
            if (provider.error != null)
              ErrorBanner(message: provider.error!),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primaryTeal,
                onRefresh: () => provider.loadOrders(refresh: true),
                child: provider.orders.isEmpty && !provider.isLoading
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          Center(child: Text('No orders yet')),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.orders.length,
                        itemBuilder: (context, index) {
                          final order = provider.orders[index];
                          return _OrderCard(
                            order: order,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AdminOrderDetailScreen(orderId: order.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Order #${order.id}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Text(
                    formatCurrency(order.totalAmount),
                    style: const TextStyle(
                      color: AppColors.primaryTeal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: AppColors.neutralGray),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                order.userName,
                style: const TextStyle(color: AppColors.neutralGray, fontSize: 13),
              ),
              const SizedBox(height: 12),
              OrderStatusIndicator(status: order.status),
            ],
          ),
        ),
      ),
    );
  }
}
