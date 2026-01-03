/// Entidad Cotización para el sistema FAMAQ
/// Representa una cotización completa con sus items
library;

import 'client.dart';
import 'product.dart';

enum QuoteStatus {
  draft('Borrador'),
  sent('Enviada'),
  accepted('Aceptada'),
  rejected('Rechazada'),
  expired('Expirada');

  final String displayName;
  const QuoteStatus(this.displayName);
}

class QuoteItem {
  final String id;
  final Product product;
  final int quantity;
  final double unitPrice;
  final double discountPercent;

  const QuoteItem({
    required this.id,
    required this.product,
    required this.quantity,
    required this.unitPrice,
    this.discountPercent = 0,
  });

  double get subtotal => unitPrice * quantity;
  double get discountAmount => subtotal * (discountPercent / 100);
  double get total => subtotal - discountAmount;

  QuoteItem copyWith({
    String? id,
    Product? product,
    int? quantity,
    double? unitPrice,
    double? discountPercent,
  }) {
    return QuoteItem(
      id: id ?? this.id,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      discountPercent: discountPercent ?? this.discountPercent,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': product.id,
        'productName': product.name,
        'productSku': product.sku,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'discountPercent': discountPercent,
      };

  factory QuoteItem.fromJson(Map<String, dynamic> json, Product product) =>
      QuoteItem(
        id: json['id'] as String,
        product: product,
        quantity: json['quantity'] as int,
        unitPrice: (json['unitPrice'] as num).toDouble(),
        discountPercent: (json['discountPercent'] as num?)?.toDouble() ?? 0,
      );
}

class Quote {
  final String id;
  final String folio;
  final Client client;
  final List<QuoteItem> items;
  final QuoteStatus status;
  final double taxRate;
  final String? notes;
  final String? termsAndConditions;
  final int validityDays;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? sentAt;
  final bool isSynced;

  const Quote({
    required this.id,
    required this.folio,
    required this.client,
    required this.items,
    this.status = QuoteStatus.draft,
    this.taxRate = 16.0, // IVA México
    this.notes,
    this.termsAndConditions,
    this.validityDays = 30,
    required this.createdAt,
    required this.updatedAt,
    this.sentAt,
    this.isSynced = false,
  });

  // Cálculos de dominio
  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get taxAmount => subtotal * (taxRate / 100);
  double get total => subtotal + taxAmount;
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  DateTime get expiresAt => createdAt.add(Duration(days: validityDays));
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Quote copyWith({
    String? id,
    String? folio,
    Client? client,
    List<QuoteItem>? items,
    QuoteStatus? status,
    double? taxRate,
    String? notes,
    String? termsAndConditions,
    int? validityDays,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? sentAt,
    bool? isSynced,
  }) {
    return Quote(
      id: id ?? this.id,
      folio: folio ?? this.folio,
      client: client ?? this.client,
      items: items ?? this.items,
      status: status ?? this.status,
      taxRate: taxRate ?? this.taxRate,
      notes: notes ?? this.notes,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      validityDays: validityDays ?? this.validityDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sentAt: sentAt ?? this.sentAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'folio': folio,
        'clientId': client.id,
        'items': items.map((e) => e.toJson()).toList(),
        'status': status.name,
        'taxRate': taxRate,
        'notes': notes,
        'termsAndConditions': termsAndConditions,
        'validityDays': validityDays,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'sentAt': sentAt?.toIso8601String(),
        'isSynced': isSynced,
        // Campos calculados para reportes
        'subtotal': subtotal,
        'taxAmount': taxAmount,
        'total': total,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Quote && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
