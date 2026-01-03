/// Entidad Producto para el sistema de cotizaciones FAMAQ
/// Categorías basadas en la estructura real de FAMAQ
library;

enum ProductCategory {
  preparacionTerreno('Preparación del Terreno', 'preparacion'),
  siembra('Siembra', 'siembra'),
  fertilizacionAspersion('Fertilización y Aspersión', 'fertilizacion'),
  cosecha('Cosecha', 'cosecha'),
  postcosecha('Postcosecha', 'postcosecha');

  final String displayName;
  final String slug;
  const ProductCategory(this.displayName, this.slug);
}

class Product {
  final String id;
  final String sku;
  final String name;
  final String description;
  final ProductCategory category;
  final double basePrice;
  final String? imageAsset;
  final List<String> features;
  final bool isActive;
  final DateTime createdAt;

  const Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.description,
    required this.category,
    required this.basePrice,
    this.imageAsset,
    this.features = const [],
    this.isActive = true,
    required this.createdAt,
  });

  Product copyWith({
    String? id,
    String? sku,
    String? name,
    String? description,
    ProductCategory? category,
    double? basePrice,
    String? imageAsset,
    List<String>? features,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      basePrice: basePrice ?? this.basePrice,
      imageAsset: imageAsset ?? this.imageAsset,
      features: features ?? this.features,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sku': sku,
        'name': name,
        'description': description,
        'category': category.name,
        'basePrice': basePrice,
        'imageAsset': imageAsset,
        'features': features,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        sku: json['sku'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        category: ProductCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => ProductCategory.preparacionTerreno,
        ),
        basePrice: (json['basePrice'] as num).toDouble(),
        imageAsset: json['imageAsset'] as String?,
        features: (json['features'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        isActive: json['isActive'] as bool? ?? true,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Product && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
