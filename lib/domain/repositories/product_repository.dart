/// Interfaz del repositorio de Productos
/// Define el contrato para operaciones de productos FAMAQ
library;

import '../entities/product.dart';

abstract class ProductRepository {
  /// Obtiene todos los productos activos
  Future<List<Product>> getAll();

  /// Obtiene un producto por ID
  Future<Product?> getById(String id);

  /// Obtiene un producto por SKU
  Future<Product?> getBySku(String sku);

  /// Busca productos por nombre o descripción
  Future<List<Product>> search(String query);

  /// Obtiene productos por categoría
  Future<List<Product>> getByCategory(ProductCategory category);

  /// Obtiene el conteo de productos por categoría
  Future<Map<ProductCategory, int>> getCategoryCounts();

  /// Crea un nuevo producto (solo admin)
  Future<Product> create(Product product);

  /// Actualiza un producto existente (solo admin)
  Future<Product> update(Product product);

  /// Desactiva un producto (soft delete)
  Future<void> deactivate(String id);

  /// Inicializa el catálogo desde seed local
  Future<void> initializeFromSeed();

  /// Stream de cambios en productos
  Stream<List<Product>> watchAll();

  /// Stream de productos por categoría
  Stream<List<Product>> watchByCategory(ProductCategory category);
}
