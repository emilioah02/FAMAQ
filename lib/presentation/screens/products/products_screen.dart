/// Pantalla de productos por categorías FAMAQ
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers/repositories_provider.dart';
import '../../../app/theme/app_theme.dart';
import '../../../domain/entities/product.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  final String? initialCategory;

  const ProductsScreen({super.key, this.initialCategory});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: ProductCategory.values.length,
      vsync: this,
      initialIndex: _getInitialIndex(),
    );
    _loadProducts();
  }

  int _getInitialIndex() {
    if (widget.initialCategory != null) {
      final index = ProductCategory.values
          .indexWhere((c) => c.name == widget.initialCategory);
      return index >= 0 ? index : 0;
    }
    return 0;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(productRepositoryProvider);
      _products = await repo.getAll();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<Product> _getProductsByCategory(ProductCategory category) {
    return _products.where((p) => p.category == category).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de Productos'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: ProductCategory.values.map((category) {
            return Tab(
              text: category.displayName,
              icon: Icon(_getCategoryIcon(category), size: 20),
            );
          }).toList(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: ProductCategory.values.map((category) {
                final categoryProducts = _getProductsByCategory(category);
                if (categoryProducts.isEmpty) {
                  return _buildEmptyCategory(category);
                }
                return RefreshIndicator(
                  onRefresh: _loadProducts,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: categoryProducts.length,
                    itemBuilder: (context, index) {
                      final product = categoryProducts[index];
                      return _ProductCard(
                        product: product,
                        onTap: () => context.push('/products/${product.id}'),
                      );
                    },
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildEmptyCategory(ProductCategory category) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getCategoryIcon(category),
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No hay productos en ${category.displayName}',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(ProductCategory category) {
    switch (category) {
      case ProductCategory.preparacionTerreno:
        return Icons.landscape;
      case ProductCategory.siembra:
        return Icons.grass;
      case ProductCategory.fertilizacionAspersion:
        return Icons.water_drop;
      case ProductCategory.cosecha:
        return Icons.agriculture;
      case ProductCategory.postcosecha:
        return Icons.warehouse;
    }
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductCard({
    required this.product,
    required this.onTap,
  });

  Color get _categoryColor {
    switch (product.category) {
      case ProductCategory.preparacionTerreno:
        return FamaqColors.categoryPreparacion;
      case ProductCategory.siembra:
        return FamaqColors.categorySiembra;
      case ProductCategory.fertilizacionAspersion:
        return FamaqColors.categoryFertilizacion;
      case ProductCategory.cosecha:
        return FamaqColors.categoryCosecha;
      case ProductCategory.postcosecha:
        return FamaqColors.categoryPostcosecha;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen placeholder
            Container(
              height: 100,
              width: double.infinity,
              color: _categoryColor.withValues(alpha: 0.1),
              child: Icon(
                Icons.agriculture,
                size: 48,
                color: _categoryColor.withValues(alpha: 0.5),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      product.sku,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${product.basePrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _categoryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
