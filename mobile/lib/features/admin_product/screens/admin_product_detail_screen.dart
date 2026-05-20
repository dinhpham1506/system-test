import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/design_icon_button.dart';
import '../../../core/utils/currency_format.dart';
import '../models/product.dart';
import '../providers/admin_product_provider.dart';
import 'admin_product_form_screen.dart';

class AdminProductDetailScreen extends StatefulWidget {
  const AdminProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  State<AdminProductDetailScreen> createState() =>
      _AdminProductDetailScreenState();
}

class _AdminProductDetailScreenState extends State<AdminProductDetailScreen> {
  Product? _product;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final product =
        await context.read<AdminProductProvider>().fetchProduct(widget.productId);
    if (mounted) {
      setState(() {
        _product = product;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Detail'),
        actions: [
          if (_product != null)
            DesignIconButton.edit(
              onPressed: () async {
                final updated = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AdminProductFormScreen(productId: widget.productId),
                  ),
                );
                if (updated == true) _load();
              },
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryTeal),
            )
          : _product == null
              ? const Center(child: Text('Product not found'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _product!.name,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          _DetailRow('Price', formatCurrency(_product!.price)),
                          _DetailRow('Stock', '${_product!.stockQuantity}'),
                          _DetailRow('Status', _product!.status.label),
                          if (_product!.description?.isNotEmpty == true)
                            _DetailRow('Description', _product!.description!),
                          if (_product!.imageUrl?.isNotEmpty == true)
                            _DetailRow('Image URL', _product!.imageUrl!),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.neutralGray),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
