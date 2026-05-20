import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../../core/widgets/design_icon_button.dart';
import '../../../core/widgets/search_bar_field.dart';
import '../models/product.dart';
import '../providers/admin_product_provider.dart';
import 'admin_product_detail_screen.dart';
import 'admin_product_form_screen.dart';

class AdminProductListScreen extends StatefulWidget {
  const AdminProductListScreen({super.key});

  @override
  State<AdminProductListScreen> createState() => _AdminProductListScreenState();
}

class _AdminProductListScreenState extends State<AdminProductListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProductProvider>().loadProducts(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onSearch(String query) async {
    final provider = context.read<AdminProductProvider>();
    provider.setSearchQuery(query);
    await provider.loadProducts(refresh: true);
  }

  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('Remove "${product.name}" permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.deleteRed)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final ok = await context.read<AdminProductProvider>().deleteProduct(product.id);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProductProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminProductFormScreen(),
            ),
          );
          if (created == true && mounted) {
            await provider.loadProducts(refresh: true);
          }
        },
        child: const Icon(Icons.add),
      ),
      body: LoadingOverlay(
        loading: provider.isLoading && provider.products.isEmpty,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SearchBarField(
                controller: _searchController,
                onChanged: (v) {
                  if (v.isEmpty) _onSearch('');
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 16, bottom: 8),
              child: Align(
                alignment: Alignment.centerRight,
                child: DesignIconButton.create(
                  icon: Icons.search,
                  tooltip: 'Search',
                  onPressed: () => _onSearch(_searchController.text),
                ),
              ),
            ),
            if (provider.error != null)
              ErrorBanner(
                message: provider.error!,
                onDismiss: () => provider.loadProducts(refresh: true),
              ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primaryTeal,
                onRefresh: () => provider.loadProducts(refresh: true),
                child: provider.products.isEmpty && !provider.isLoading
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          Center(child: Text('No products found')),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.products.length,
                        itemBuilder: (context, index) {
                          final product = provider.products[index];
                          return _ProductCard(
                            product: product,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AdminProductDetailScreen(productId: product.id),
                              ),
                            ),
                            onEdit: () async {
                              final updated = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdminProductFormScreen(
                                    productId: product.id,
                                  ),
                                ),
                              );
                              if (updated == true && mounted) {
                                await provider.loadProducts(refresh: true);
                              }
                            },
                            onDelete: () => _confirmDelete(product),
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

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const DesignIconBadge(
                icon: Icons.shopping_basket_outlined,
                color: AppColors.primaryTeal,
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
                      'Stock: ${product.stockQuantity} · ${product.status.label}',
                      style: const TextStyle(
                        color: AppColors.neutralGray,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              DesignIconButton.edit(onPressed: onEdit),
              const SizedBox(width: 4),
              DesignIconButton.delete(onPressed: onDelete),
            ],
          ),
        ),
      ),
    );
  }
}
