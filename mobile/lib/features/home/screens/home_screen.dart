import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/design_icon_button.dart';
import '../../admin_order/screens/admin_order_list_screen.dart';
import '../../admin_product/screens/admin_product_list_screen.dart';
import '../../auth/providers/auth_provider.dart';
import '../../user_product/screens/user_product_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<AuthProvider, _HomeHeader>(
      selector: (_, auth) => _HomeHeader(
        name: auth.session?.name ?? 'User',
        isAdmin: auth.isAdmin,
      ),
      builder: (context, header, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Retail app'),
            actions: [
              DesignIconButton.secondary(
                icon: Icons.logout,
                tooltip: 'Logout',
                onPressed: () => context.read<AuthProvider>().logout(),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${header.name}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.tertiaryBlue,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  header.isAdmin ? 'Administrator' : 'Customer',
                  style: const TextStyle(color: AppColors.neutralGray),
                ),
                const SizedBox(height: 32),
                if (header.isAdmin) ...[
                  _NavCard(
                    icon: Icons.inventory_2_outlined,
                    title: 'Manage Products',
                    subtitle: 'List, add, edit, delete products',
                    color: AppColors.primaryTeal,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminProductListScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _NavCard(
                    icon: Icons.receipt_long_outlined,
                    title: 'View Orders',
                    subtitle: 'Browse and inspect customer orders',
                    color: AppColors.tertiaryBlue,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminOrderListScreen(),
                      ),
                    ),
                  ),
                ] else ...[
                  _NavCard(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Shop Products',
                    subtitle: 'Browse products and place orders',
                    color: AppColors.secondaryOrange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const UserProductListScreen(),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

@immutable
class _HomeHeader {
  const _HomeHeader({required this.name, required this.isAdmin});

  final String name;
  final bool isAdmin;

  @override
  bool operator ==(Object other) =>
      other is _HomeHeader && other.name == name && other.isAdmin == isAdmin;

  @override
  int get hashCode => Object.hash(name, isAdmin);
}

class _NavCard extends StatelessWidget {
  const _NavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                DesignIconBadge(icon: icon, color: color, size: 52),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.neutralGray,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.neutralGray),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
