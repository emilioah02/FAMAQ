/// Implementación local del repositorio de productos
/// Carga datos desde seed y los mantiene en memoria
library;

import 'dart:async';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../seed/products_seed.dart';

class LocalProductRepository implements ProductRepository {
  final List<Product> _products = [];
  final _controller = StreamController<List<Product>>.broadcast();
  bool _initialized = false;

  LocalProductRepository() {
    initializeFromSeed();
  }

  @override
  Future<void> initializeFromSeed() async {
    if (_initialized) return;

    final now = DateTime.now();
    for (final data in productsSeed) {
      _products.add(Product(
        id: data['id'] as String,
        sku: data['sku'] as String,
        name: data['name'] as String,
        description: data['description'] as String,
        category: ProductCategory.values.firstWhere(
          (e) => e.name == data['category'],
          orElse: () => ProductCategory.preparacionTerreno,
        ),
        basePrice: (data['basePrice'] as num).toDouble(),
        features: List<String>.from(data['features'] as List),
        createdAt: now,
      ));
    }
    _initialized = true;
    _notifyListeners();
  }

  void _notifyListeners() {
    _controller.add(List.unmodifiable(_products));
  }

  @override
  Future<List<Product>> getAll() async {
    return List.unmodifiable(_products.where((p) => p.isActive));
  }

  @override
  Future<Product?> getById(String id) async {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Product?> getBySku(String sku) async {
    try {
      return _products.firstWhere((p) => p.sku == sku);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<Product>> search(String query) async {
    final lowerQuery = query.toLowerCase();
    return _products.where((p) {
      return p.isActive &&
          (p.name.toLowerCase().contains(lowerQuery) ||
              p.description.toLowerCase().contains(lowerQuery) ||
              p.sku.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  @override
  Future<List<Product>> getByCategory(ProductCategory category) async {
    return _products.where((p) => p.isActive && p.category == category).toList();
  }

  @override
  Future<Map<ProductCategory, int>> getCategoryCounts() async {
    final counts = <ProductCategory, int>{};
    for (final category in ProductCategory.values) {
      counts[category] =
          _products.where((p) => p.isActive && p.category == category).length;
    }
    return counts;
  }

  @override
  Future<Product> create(Product product) async {
    final newProduct = product.copyWith(
      id: 'prod-${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
    );
    _products.add(newProduct);
    _notifyListeners();
    return newProduct;
  }

  @override
  Future<Product> update(Product product) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index == -1) {
      throw Exception('Producto no encontrado: ${product.id}');
    }
    _products[index] = product;
    _notifyListeners();
    return product;
  }

  @override
  Future<void> deactivate(String id) async {
    final index = _products.indexWhere((p) => p.id == id);
    if (index != -1) {
      _products[index] = _products[index].copyWith(isActive: false);
      _notifyListeners();
    }
  }

  @override
  Stream<List<Product>> watchAll() => _controller.stream;

  @override
  Stream<List<Product>> watchByCategory(ProductCategory category) {
    return _controller.stream
        .map((products) => products.where((p) => p.category == category).toList());
  }

  void dispose() {
    _controller.close();
  }
}
