import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../../core/widgets/design_icon_button.dart';
import '../../../core/widgets/search_bar_field.dart';
import '../../admin_product/models/product.dart';
import '../providers/user_product_provider.dart';
import 'cart_bottom_sheet.dart';

class UserProductListScreen extends StatefulWidget {
  const UserProductListScreen({super.key});

  @override
  State<UserProductListScreen> createState() => _UserProductListScreenState();
}

class _UserProductListScreenState extends State<UserProductListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProductProvider>().loadProducts(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCart() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const CartBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProductProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              DesignIconButton.secondary(
                icon: Icons.shopping_cart_outlined,
                tooltip: 'Cart',
                onPressed: provider.cartCount > 0 ? _openCart : null,
              ),
              if (provider.cartCount > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.secondaryOrange,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      '${provider.cartCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LoadingOverlay(
        loading: provider.isLoading && provider.products.isEmpty,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SearchBarField(
                controller: _searchController,
                hintText: 'Search products...',
                onChanged: provider.setSearchQuery,
              ),
            ),
            if (provider.error != null)
              ErrorBanner(message: provider.error!),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primaryTeal,
                onRefresh: () => provider.loadProducts(refresh: true),
                child: provider.products.isEmpty && !provider.isLoading
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          Center(child: Text('No products available')),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.products.length,
                        itemBuilder: (context, index) {
                          final product = provider.products[index];
                          return _UserProductCard(product: product);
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

class _UserProductCard extends StatelessWidget {
  const _UserProductCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<UserProductProvider>();
    final inCart = provider.cartItems
        .where((c) => c.product.id == product.id)
        .firstOrNull;
    final qty = inCart?.quantity ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const DesignIconBadge(
              icon: Icons.local_offer_outlined,
              color: AppColors.secondaryOrange,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatCurrency(product.price),
                    style: const TextStyle(color: AppColors.primaryTeal),
                  ),
                  Text(
                    'In stock: ${product.stockQuantity}',
                    style: const TextStyle(
                      color: AppColors.neutralGray,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (qty > 0) ...[
              DesignIconButton.secondary(
                icon: Icons.remove,
                onPressed: () => provider.removeFromCart(product.id),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
            DesignIconButton.create(
              tooltip: 'Add to cart',
              onPressed: product.stockQuantity > 0
                  ? () => provider.addToCart(product)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
