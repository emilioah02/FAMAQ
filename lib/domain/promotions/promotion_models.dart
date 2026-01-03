/// Motor de Promociones FAMAQ - Modelos de Dominio
/// Versión: 1.0
///
/// Este archivo contiene todos los modelos necesarios para el motor de promociones.
/// Diseñado para ser determinístico y explicable (sin IA).

library promotion_models;

// ============================================================================
// MODELOS DE ENTRADA
// ============================================================================

/// Cliente que solicita la cotización
class PromotionClient {
  final String id;
  final String name;
  final String segment; // NUEVO, RECURRENTE, MAYORISTA, GOBIERNO, DISTRIBUIDOR
  final String? location;
  final List<String> tags;

  const PromotionClient({
    required this.id,
    required this.name,
    required this.segment,
    this.location,
    this.tags = const [],
  });

  factory PromotionClient.fromJson(Map<String, dynamic> json) {
    return PromotionClient(
      id: json['id'] as String,
      name: json['name'] as String,
      segment: json['segment'] as String,
      location: json['location'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'segment': segment,
    if (location != null) 'location': location,
    'tags': tags,
  };
}

/// Item de línea en la cotización
class QuoteItem {
  final String productId;
  final String name;
  final String category;
  final int qty;
  final double unitPrice;
  final double lineTotal;

  const QuoteItem({
    required this.productId,
    required this.name,
    required this.category,
    required this.qty,
    required this.unitPrice,
    required this.lineTotal,
  });

  factory QuoteItem.fromJson(Map<String, dynamic> json) {
    return QuoteItem(
      productId: json['productId'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      qty: json['qty'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      lineTotal: (json['lineTotal'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'category': category,
    'qty': qty,
    'unitPrice': unitPrice,
    'lineTotal': lineTotal,
  };
}

/// Cotización a evaluar
class PromotionQuote {
  final String id;
  final String currency;
  final double subtotal;
  final double tax;
  final double total;
  final List<QuoteItem> items;
  final DateTime createdAt;

  const PromotionQuote({
    required this.id,
    required this.currency,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.items,
    required this.createdAt,
  });

  /// Calcula el mapa de categorías con sus montos
  Map<String, double> get categoriesMix {
    final mix = <String, double>{};
    for (final item in items) {
      mix[item.category] = (mix[item.category] ?? 0) + item.lineTotal;
    }
    return mix;
  }

  /// Lista de categorías presentes
  List<String> get categoriesPresent => categoriesMix.keys.toList();

  /// Cantidad total de items
  int get totalQty => items.fold(0, (sum, item) => sum + item.qty);

  factory PromotionQuote.fromJson(Map<String, dynamic> json) {
    return PromotionQuote(
      id: json['id'] as String,
      currency: json['currency'] as String,
      subtotal: (json['subtotal'] as num).toDouble(),
      tax: (json['tax'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      items: (json['items'] as List<dynamic>)
          .map((e) => QuoteItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'currency': currency,
    'subtotal': subtotal,
    'tax': tax,
    'total': total,
    'items': items.map((e) => e.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };
}

/// Contexto adicional de la cotización
class PromotionContext {
  final String? season; // siembra, cosecha, postcosecha, general
  final String? channel; // whatsapp, email, in_person, web
  final String? paymentMethod; // cash, transfer, credit

  const PromotionContext({
    this.season,
    this.channel,
    this.paymentMethod,
  });

  factory PromotionContext.fromJson(Map<String, dynamic> json) {
    return PromotionContext(
      season: json['season'] as String?,
      channel: json['channel'] as String?,
      paymentMethod: json['paymentMethod'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    if (season != null) 'season': season,
    if (channel != null) 'channel': channel,
    if (paymentMethod != null) 'paymentMethod': paymentMethod,
  };
}

/// Entrada completa para el motor de promociones
class PromotionInput {
  final PromotionClient client;
  final PromotionQuote quote;
  final PromotionContext context;

  const PromotionInput({
    required this.client,
    required this.quote,
    this.context = const PromotionContext(),
  });

  factory PromotionInput.fromJson(Map<String, dynamic> json) {
    return PromotionInput(
      client: PromotionClient.fromJson(json['client'] as Map<String, dynamic>),
      quote: PromotionQuote.fromJson(json['quote'] as Map<String, dynamic>),
      context: json['context'] != null
          ? PromotionContext.fromJson(json['context'] as Map<String, dynamic>)
          : const PromotionContext(),
    );
  }
}

// ============================================================================
// MODELOS DE REGLAS DE PROMOCIÓN
// ============================================================================

/// Tier de descuento por volumen
class VolumeTier {
  final int minQty;
  final double percentOff;

  const VolumeTier({required this.minQty, required this.percentOff});

  factory VolumeTier.fromJson(Map<String, dynamic> json) {
    return VolumeTier(
      minQty: json['minQty'] as int,
      percentOff: (json['percentOff'] as num).toDouble(),
    );
  }
}

/// Descuento por volumen escalonado
class VolumeDiscount {
  final List<VolumeTier> tiers;

  const VolumeDiscount({required this.tiers});

  factory VolumeDiscount.fromJson(Map<String, dynamic> json) {
    return VolumeDiscount(
      tiers: (json['tiers'] as List<dynamic>)
          .map((e) => VolumeTier.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Obtiene el tier aplicable para una cantidad dada
  VolumeTier? getApplicableTier(int qty) {
    // Ordenar descendente y encontrar el primer tier que aplique
    final sortedTiers = List<VolumeTier>.from(tiers)
      ..sort((a, b) => b.minQty.compareTo(a.minQty));

    for (final tier in sortedTiers) {
      if (qty >= tier.minQty) {
        return tier;
      }
    }
    return null;
  }
}

/// Servicio gratuito como beneficio no monetario
class FreeService {
  final String service;
  final String description;
  final double estimatedValue;
  final String? conditions;

  const FreeService({
    required this.service,
    required this.description,
    required this.estimatedValue,
    this.conditions,
  });

  factory FreeService.fromJson(Map<String, dynamic> json) {
    return FreeService(
      service: json['service'] as String,
      description: json['description'] as String,
      estimatedValue: (json['estimatedValue'] as num).toDouble(),
      conditions: json['conditions'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'service': service,
    'description': description,
    'estimatedValue': estimatedValue,
    if (conditions != null) 'conditions': conditions,
  };
}

/// Condiciones que deben cumplirse para aplicar la promoción
class PromotionConditions {
  // Por cliente
  final List<String>? segments;
  final List<String>? segmentsExclude;
  final List<String>? tagsInclude;
  final List<String>? tagsRequireAll;

  // Por cotización - montos
  final double? minSubtotal;
  final double? maxSubtotal;
  final double? minTotal;

  // Por cotización - cantidades
  final int? minQty;
  final int? minLineItems;

  // Por categorías
  final List<String>? categoriesInclude;
  final List<String>? categoriesRequireAll;
  final List<String>? categoriesExclude;
  final int? minCategoriesCount;
  final Map<String, double>? categoryMinAmount;

  // Por productos
  final List<String>? productsInclude;
  final List<String>? productsExclude;

  // Por contexto
  final List<String>? seasons;
  final List<String>? channels;
  final List<String>? paymentMethods;

  // Por ubicación
  final List<String>? locationsInclude;
  final List<String>? locationsExclude;

  const PromotionConditions({
    this.segments,
    this.segmentsExclude,
    this.tagsInclude,
    this.tagsRequireAll,
    this.minSubtotal,
    this.maxSubtotal,
    this.minTotal,
    this.minQty,
    this.minLineItems,
    this.categoriesInclude,
    this.categoriesRequireAll,
    this.categoriesExclude,
    this.minCategoriesCount,
    this.categoryMinAmount,
    this.productsInclude,
    this.productsExclude,
    this.seasons,
    this.channels,
    this.paymentMethods,
    this.locationsInclude,
    this.locationsExclude,
  });

  factory PromotionConditions.fromJson(Map<String, dynamic> json) {
    return PromotionConditions(
      segments: (json['segments'] as List<dynamic>?)?.cast<String>(),
      segmentsExclude: (json['segmentsExclude'] as List<dynamic>?)?.cast<String>(),
      tagsInclude: (json['tagsInclude'] as List<dynamic>?)?.cast<String>(),
      tagsRequireAll: (json['tagsRequireAll'] as List<dynamic>?)?.cast<String>(),
      minSubtotal: (json['minSubtotal'] as num?)?.toDouble(),
      maxSubtotal: (json['maxSubtotal'] as num?)?.toDouble(),
      minTotal: (json['minTotal'] as num?)?.toDouble(),
      minQty: json['minQty'] as int?,
      minLineItems: json['minLineItems'] as int?,
      categoriesInclude: (json['categoriesInclude'] as List<dynamic>?)?.cast<String>(),
      categoriesRequireAll: (json['categoriesRequireAll'] as List<dynamic>?)?.cast<String>(),
      categoriesExclude: (json['categoriesExclude'] as List<dynamic>?)?.cast<String>(),
      minCategoriesCount: json['minCategoriesCount'] as int?,
      categoryMinAmount: (json['categoryMinAmount'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
      productsInclude: (json['productsInclude'] as List<dynamic>?)?.cast<String>(),
      productsExclude: (json['productsExclude'] as List<dynamic>?)?.cast<String>(),
      seasons: (json['seasons'] as List<dynamic>?)?.cast<String>(),
      channels: (json['channels'] as List<dynamic>?)?.cast<String>(),
      paymentMethods: (json['paymentMethods'] as List<dynamic>?)?.cast<String>(),
      locationsInclude: (json['locationsInclude'] as List<dynamic>?)?.cast<String>(),
      locationsExclude: (json['locationsExclude'] as List<dynamic>?)?.cast<String>(),
    );
  }
}

/// Beneficios que otorga la promoción
class PromotionBenefits {
  final double? percentOff;
  final List<String>? percentOffCategories;
  final double? amountOff;
  final VolumeDiscount? volumeDiscount;
  final List<FreeService>? freeServices;
  final String? messageTemplate;
  final String? internalNote;

  const PromotionBenefits({
    this.percentOff,
    this.percentOffCategories,
    this.amountOff,
    this.volumeDiscount,
    this.freeServices,
    this.messageTemplate,
    this.internalNote,
  });

  factory PromotionBenefits.fromJson(Map<String, dynamic> json) {
    return PromotionBenefits(
      percentOff: (json['percentOff'] as num?)?.toDouble(),
      percentOffCategories: (json['percentOffCategories'] as List<dynamic>?)?.cast<String>(),
      amountOff: (json['amountOff'] as num?)?.toDouble(),
      volumeDiscount: json['volumeDiscount'] != null
          ? VolumeDiscount.fromJson(json['volumeDiscount'] as Map<String, dynamic>)
          : null,
      freeServices: (json['freeServices'] as List<dynamic>?)
          ?.map((e) => FreeService.fromJson(e as Map<String, dynamic>))
          .toList(),
      messageTemplate: json['messageTemplate'] as String?,
      internalNote: json['internalNote'] as String?,
    );
  }
}

/// Límites y topes para proteger margen
class PromotionLimits {
  final double? maxDiscountAmount;
  final double? maxDiscountPercent;
  final int? maxUsesPerClient;
  final int? maxUsesTotal;
  final double? minMarginPercent;

  const PromotionLimits({
    this.maxDiscountAmount,
    this.maxDiscountPercent,
    this.maxUsesPerClient,
    this.maxUsesTotal,
    this.minMarginPercent,
  });

  factory PromotionLimits.fromJson(Map<String, dynamic> json) {
    return PromotionLimits(
      maxDiscountAmount: (json['maxDiscountAmount'] as num?)?.toDouble(),
      maxDiscountPercent: (json['maxDiscountPercent'] as num?)?.toDouble(),
      maxUsesPerClient: json['maxUsesPerClient'] as int?,
      maxUsesTotal: json['maxUsesTotal'] as int?,
      minMarginPercent: (json['minMarginPercent'] as num?)?.toDouble(),
    );
  }
}

/// Vigencia temporal de la promoción
class PromotionValidity {
  final DateTime? startDate;
  final DateTime? endDate;
  final List<int>? daysOfWeek;

  const PromotionValidity({
    this.startDate,
    this.endDate,
    this.daysOfWeek,
  });

  factory PromotionValidity.fromJson(Map<String, dynamic> json) {
    return PromotionValidity(
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : null,
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : null,
      daysOfWeek: (json['daysOfWeek'] as List<dynamic>?)?.cast<int>(),
    );
  }

  /// Verifica si la promoción está vigente en una fecha dada
  bool isValidOn(DateTime date) {
    if (startDate != null && date.isBefore(startDate!)) {
      return false;
    }
    if (endDate != null && date.isAfter(endDate!.add(const Duration(days: 1)))) {
      return false;
    }
    if (daysOfWeek != null && !daysOfWeek!.contains(date.weekday % 7)) {
      return false;
    }
    return true;
  }
}

/// Información de auditoría
class PromotionAudit {
  final String reasonTemplate;
  final String? createdBy;
  final DateTime? createdAt;
  final String? lastModifiedBy;
  final DateTime? lastModifiedAt;
  final int? version;

  const PromotionAudit({
    required this.reasonTemplate,
    this.createdBy,
    this.createdAt,
    this.lastModifiedBy,
    this.lastModifiedAt,
    this.version,
  });

  factory PromotionAudit.fromJson(Map<String, dynamic> json) {
    return PromotionAudit(
      reasonTemplate: json['reasonTemplate'] as String,
      createdBy: json['createdBy'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      lastModifiedBy: json['lastModifiedBy'] as String?,
      lastModifiedAt: json['lastModifiedAt'] != null
          ? DateTime.parse(json['lastModifiedAt'] as String)
          : null,
      version: json['version'] as int?,
    );
  }
}

/// Regla de promoción completa
class Promotion {
  final String id;
  final String name;
  final String description;
  final bool active;
  final int priority;
  final bool stackable;
  final String? stackGroup;
  final PromotionConditions conditions;
  final PromotionBenefits benefits;
  final PromotionLimits limits;
  final PromotionValidity validity;
  final PromotionAudit audit;

  const Promotion({
    required this.id,
    required this.name,
    required this.description,
    required this.active,
    required this.priority,
    required this.stackable,
    this.stackGroup,
    required this.conditions,
    required this.benefits,
    required this.limits,
    required this.validity,
    required this.audit,
  });

  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      active: json['active'] as bool,
      priority: json['priority'] as int,
      stackable: json['stackable'] as bool,
      stackGroup: json['stackGroup'] as String?,
      conditions: PromotionConditions.fromJson(
        json['conditions'] as Map<String, dynamic>? ?? {},
      ),
      benefits: PromotionBenefits.fromJson(
        json['benefits'] as Map<String, dynamic>? ?? {},
      ),
      limits: PromotionLimits.fromJson(
        json['limits'] as Map<String, dynamic>? ?? {},
      ),
      validity: PromotionValidity.fromJson(
        json['validity'] as Map<String, dynamic>? ?? {},
      ),
      audit: PromotionAudit.fromJson(
        json['audit'] as Map<String, dynamic>,
      ),
    );
  }
}

/// Contenedor del archivo de promociones
class PromotionsFile {
  final Map<String, dynamic> metadata;
  final List<Promotion> promotions;

  const PromotionsFile({
    required this.metadata,
    required this.promotions,
  });

  factory PromotionsFile.fromJson(Map<String, dynamic> json) {
    return PromotionsFile(
      metadata: json['metadata'] as Map<String, dynamic>,
      promotions: (json['promotions'] as List<dynamic>)
          .map((e) => Promotion.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ============================================================================
// MODELOS DE SALIDA
// ============================================================================

/// Detalle de una promoción aplicada
class AppliedPromotion {
  final String promoId;
  final String name;
  final double discountAmount;
  final double discountPercent;
  final String reason;
  final String? messageTemplate;

  const AppliedPromotion({
    required this.promoId,
    required this.name,
    required this.discountAmount,
    required this.discountPercent,
    required this.reason,
    this.messageTemplate,
  });

  Map<String, dynamic> toJson() => {
    'promoId': promoId,
    'name': name,
    'discountAmount': discountAmount,
    'discountPercent': discountPercent,
    'reason': reason,
    if (messageTemplate != null) 'messageTemplate': messageTemplate,
  };
}

/// Resumen del breakdown de descuentos
class DiscountBreakdownSummary {
  final double monetaryDiscount;
  final double nonMonetaryValue;
  final double totalBenefit;

  const DiscountBreakdownSummary({
    required this.monetaryDiscount,
    required this.nonMonetaryValue,
    required this.totalBenefit,
  });

  Map<String, dynamic> toJson() => {
    'monetaryDiscount': monetaryDiscount,
    'nonMonetaryValue': nonMonetaryValue,
    'totalBenefit': totalBenefit,
  };
}

/// Breakdown completo de descuentos
class DiscountBreakdown {
  final List<AppliedPromotion> byPromo;
  final DiscountBreakdownSummary summary;

  const DiscountBreakdown({
    required this.byPromo,
    required this.summary,
  });

  Map<String, dynamic> toJson() => {
    'byPromo': byPromo.map((e) => e.toJson()).toList(),
    'summary': summary.toJson(),
  };
}

/// Resultado de la evaluación de promociones
class PromotionResult {
  final List<AppliedPromotion> appliedPromotions;
  final double discountTotal;
  final double discountPercent;
  final List<FreeService> nonMonetaryBenefits;
  final double nonMonetaryValue;
  final double finalSubtotal;
  final double finalTax;
  final double finalTotal;
  final double originalTotal;
  final double savings;
  final List<String> reasons;
  final DiscountBreakdown breakdown;
  final DateTime evaluatedAt;

  const PromotionResult({
    required this.appliedPromotions,
    required this.discountTotal,
    required this.discountPercent,
    required this.nonMonetaryBenefits,
    required this.nonMonetaryValue,
    required this.finalSubtotal,
    required this.finalTax,
    required this.finalTotal,
    required this.originalTotal,
    required this.savings,
    required this.reasons,
    required this.breakdown,
    required this.evaluatedAt,
  });

  /// Sin promociones aplicadas
  factory PromotionResult.none({
    required double subtotal,
    required double tax,
    required double total,
  }) {
    return PromotionResult(
      appliedPromotions: const [],
      discountTotal: 0,
      discountPercent: 0,
      nonMonetaryBenefits: const [],
      nonMonetaryValue: 0,
      finalSubtotal: subtotal,
      finalTax: tax,
      finalTotal: total,
      originalTotal: total,
      savings: 0,
      reasons: const ['No se encontraron promociones aplicables'],
      breakdown: const DiscountBreakdown(
        byPromo: [],
        summary: DiscountBreakdownSummary(
          monetaryDiscount: 0,
          nonMonetaryValue: 0,
          totalBenefit: 0,
        ),
      ),
      evaluatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'appliedPromotions': appliedPromotions.map((e) => e.toJson()).toList(),
    'discountTotal': discountTotal,
    'discountPercent': discountPercent,
    'nonMonetaryBenefits': nonMonetaryBenefits.map((e) => e.toJson()).toList(),
    'nonMonetaryValue': nonMonetaryValue,
    'finalSubtotal': finalSubtotal,
    'finalTax': finalTax,
    'finalTotal': finalTotal,
    'originalTotal': originalTotal,
    'savings': savings,
    'reasons': reasons,
    'breakdown': breakdown.toJson(),
    'evaluatedAt': evaluatedAt.toIso8601String(),
  };

  @override
  String toString() {
    final buffer = StringBuffer();
    buffer.writeln('=== RESULTADO DE PROMOCIONES ===');
    buffer.writeln('Promociones aplicadas: ${appliedPromotions.length}');
    buffer.writeln('Descuento total: \$${discountTotal.toStringAsFixed(2)} (${discountPercent.toStringAsFixed(2)}%)');
    buffer.writeln('Beneficios no monetarios: ${nonMonetaryBenefits.length} (valor: \$${nonMonetaryValue.toStringAsFixed(2)})');
    buffer.writeln('');
    buffer.writeln('Original: \$${originalTotal.toStringAsFixed(2)}');
    buffer.writeln('Final: \$${finalTotal.toStringAsFixed(2)}');
    buffer.writeln('Ahorro total: \$${savings.toStringAsFixed(2)}');
    buffer.writeln('');
    buffer.writeln('Razones:');
    for (final reason in reasons) {
      buffer.writeln('  • $reason');
    }
    return buffer.toString();
  }
}
