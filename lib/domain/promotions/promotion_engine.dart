/// Motor de Promociones FAMAQ - Lógica de Evaluación
/// Versión: 1.0
///
/// Este motor evalúa reglas de promoción de forma determinística.
/// Diseñado para ser explicable y auditable.

import 'promotion_models.dart';

/// Motor de evaluación de promociones
///
/// Responsabilidades:
/// 1. Filtrar promociones activas y vigentes
/// 2. Evaluar condiciones de cada promoción
/// 3. Resolver conflictos de stackability
/// 4. Calcular descuentos con topes
/// 5. Generar razones de auditoría
class PromotionEngine {
  final List<Promotion> _promotions;
  final DateTime _evaluationDate;

  PromotionEngine({
    required List<Promotion> promotions,
    DateTime? evaluationDate,
  })  : _promotions = promotions,
        _evaluationDate = evaluationDate ?? DateTime.now();

  /// Punto de entrada principal del motor
  ///
  /// Evalúa todas las promociones aplicables y retorna el resultado
  /// con descuentos, beneficios y razones de auditoría.
  PromotionResult evaluate(PromotionInput input) {
    // 1. Preparar datos derivados
    final derivedData = _DerivedData.from(input);

    // 2. Filtrar promociones activas y vigentes
    final activePromos = _filterActiveAndValid();

    // 3. Evaluar condiciones y obtener elegibles
    final eligiblePromos = _evaluateEligibility(activePromos, input, derivedData);

    if (eligiblePromos.isEmpty) {
      return PromotionResult.none(
        subtotal: input.quote.subtotal,
        tax: input.quote.tax,
        total: input.quote.total,
      );
    }

    // 4. Resolver conflictos de stackability
    final applicablePromos = _resolveStackability(eligiblePromos, input, derivedData);

    // 5. Calcular descuentos y beneficios
    return _calculateResults(applicablePromos, input, derivedData);
  }

  /// Filtra promociones activas y dentro de vigencia
  List<Promotion> _filterActiveAndValid() {
    return _promotions
        .where((p) => p.active)
        .where((p) => p.validity.isValidOn(_evaluationDate))
        .toList()
      // Ordenar por prioridad descendente (mayor = evalúa primero)
      ..sort((a, b) => b.priority.compareTo(a.priority));
  }

  /// Evalúa qué promociones cumplen sus condiciones
  List<Promotion> _evaluateEligibility(
    List<Promotion> promos,
    PromotionInput input,
    _DerivedData derived,
  ) {
    return promos.where((p) => _checkConditions(p.conditions, input, derived)).toList();
  }

  /// Verifica todas las condiciones de una promoción (AND lógico)
  bool _checkConditions(
    PromotionConditions cond,
    PromotionInput input,
    _DerivedData derived,
  ) {
    final client = input.client;
    final quote = input.quote;
    final context = input.context;

    // --- Condiciones de segmento ---
    if (cond.segments != null && cond.segments!.isNotEmpty) {
      if (!cond.segments!.contains(client.segment)) {
        return false;
      }
    }

    if (cond.segmentsExclude != null && cond.segmentsExclude!.isNotEmpty) {
      if (cond.segmentsExclude!.contains(client.segment)) {
        return false;
      }
    }

    // --- Condiciones de tags ---
    if (cond.tagsInclude != null && cond.tagsInclude!.isNotEmpty) {
      // Cliente debe tener AL MENOS uno de los tags
      if (!cond.tagsInclude!.any((tag) => client.tags.contains(tag))) {
        return false;
      }
    }

    if (cond.tagsRequireAll != null && cond.tagsRequireAll!.isNotEmpty) {
      // Cliente debe tener TODOS los tags
      if (!cond.tagsRequireAll!.every((tag) => client.tags.contains(tag))) {
        return false;
      }
    }

    // --- Condiciones de monto ---
    if (cond.minSubtotal != null && quote.subtotal < cond.minSubtotal!) {
      return false;
    }

    if (cond.maxSubtotal != null && quote.subtotal > cond.maxSubtotal!) {
      return false;
    }

    if (cond.minTotal != null && quote.total < cond.minTotal!) {
      return false;
    }

    // --- Condiciones de cantidad ---
    if (cond.minQty != null && derived.totalQty < cond.minQty!) {
      return false;
    }

    if (cond.minLineItems != null && quote.items.length < cond.minLineItems!) {
      return false;
    }

    // --- Condiciones de categorías ---
    if (cond.categoriesInclude != null && cond.categoriesInclude!.isNotEmpty) {
      // Debe incluir AL MENOS una de las categorías
      if (!cond.categoriesInclude!.any((cat) => derived.categoriesPresent.contains(cat))) {
        return false;
      }
    }

    if (cond.categoriesRequireAll != null && cond.categoriesRequireAll!.isNotEmpty) {
      // Debe incluir TODAS las categorías
      if (!cond.categoriesRequireAll!.every((cat) => derived.categoriesPresent.contains(cat))) {
        return false;
      }
    }

    if (cond.categoriesExclude != null && cond.categoriesExclude!.isNotEmpty) {
      // NO debe incluir ninguna de las categorías excluidas
      if (cond.categoriesExclude!.any((cat) => derived.categoriesPresent.contains(cat))) {
        return false;
      }
    }

    if (cond.minCategoriesCount != null) {
      if (derived.categoriesPresent.length < cond.minCategoriesCount!) {
        return false;
      }
    }

    // --- Condiciones de productos ---
    if (cond.productsInclude != null && cond.productsInclude!.isNotEmpty) {
      final productIds = quote.items.map((i) => i.productId).toSet();
      if (!cond.productsInclude!.any((pid) => productIds.contains(pid))) {
        return false;
      }
    }

    if (cond.productsExclude != null && cond.productsExclude!.isNotEmpty) {
      final productIds = quote.items.map((i) => i.productId).toSet();
      if (cond.productsExclude!.any((pid) => productIds.contains(pid))) {
        return false;
      }
    }

    // --- Condiciones de contexto ---
    if (cond.seasons != null && cond.seasons!.isNotEmpty) {
      if (context.season != null && !cond.seasons!.contains(context.season)) {
        return false;
      }
      // Si no hay season en contexto pero la promo la requiere, la consideramos elegible
      // (no penalizar por falta de dato)
    }

    if (cond.channels != null && cond.channels!.isNotEmpty) {
      if (context.channel != null && !cond.channels!.contains(context.channel)) {
        return false;
      }
    }

    if (cond.paymentMethods != null && cond.paymentMethods!.isNotEmpty) {
      if (context.paymentMethod != null && !cond.paymentMethods!.contains(context.paymentMethod)) {
        return false;
      }
    }

    // --- Condiciones de ubicación ---
    if (cond.locationsInclude != null && cond.locationsInclude!.isNotEmpty) {
      if (client.location != null && !cond.locationsInclude!.contains(client.location)) {
        return false;
      }
    }

    if (cond.locationsExclude != null && cond.locationsExclude!.isNotEmpty) {
      if (client.location != null && cond.locationsExclude!.contains(client.location)) {
        return false;
      }
    }

    // Todas las condiciones pasaron
    return true;
  }

  /// Resuelve conflictos de stackability entre promociones
  ///
  /// Reglas:
  /// 1. Si una promo es non-stackable, excluye a las stackable
  /// 2. Promos del mismo stackGroup son mutuamente excluyentes
  /// 3. Se mantiene la de mayor prioridad (ya vienen ordenadas)
  List<Promotion> _resolveStackability(
    List<Promotion> eligiblePromos,
    PromotionInput input,
    _DerivedData derived,
  ) {
    final result = <Promotion>[];
    final usedStackGroups = <String>{};
    var hasNonStackable = false;
    Promotion? bestNonStackable;

    for (final promo in eligiblePromos) {
      // Caso 1: Ya hay una non-stackable aplicada
      if (hasNonStackable) {
        if (!promo.stackable) {
          // Comparar beneficio - quedarse con la mejor
          final currentBenefit = _estimateBenefit(promo, input, derived);
          final bestBenefit = _estimateBenefit(bestNonStackable!, input, derived);

          if (currentBenefit > bestBenefit) {
            result.remove(bestNonStackable);
            bestNonStackable = promo;
            result.add(promo);
          }
        }
        // Las stackable no se pueden combinar con non-stackable
        continue;
      }

      // Caso 2: Verificar grupo de exclusión mutua
      if (promo.stackGroup != null) {
        if (usedStackGroups.contains(promo.stackGroup)) {
          continue; // Ya hay otra del mismo grupo
        }
        usedStackGroups.add(promo.stackGroup!);
      }

      // Caso 3: Esta es non-stackable
      if (!promo.stackable) {
        hasNonStackable = true;
        bestNonStackable = promo;
        // Limpiar promos stackables previas
        result.removeWhere((p) => p.stackable);
      }

      result.add(promo);
    }

    return result;
  }

  /// Estima el beneficio monetario de una promoción (para comparación)
  double _estimateBenefit(
    Promotion promo,
    PromotionInput input,
    _DerivedData derived,
  ) {
    var benefit = 0.0;
    final benefits = promo.benefits;

    if (benefits.percentOff != null) {
      var base = input.quote.subtotal;
      if (benefits.percentOffCategories != null) {
        base = _calculateCategoryTotal(benefits.percentOffCategories!, derived.categoriesMix);
      }
      benefit = base * (benefits.percentOff! / 100);
    }

    if (benefits.amountOff != null) {
      benefit += benefits.amountOff!;
    }

    if (benefits.volumeDiscount != null) {
      final tier = benefits.volumeDiscount!.getApplicableTier(derived.totalQty);
      if (tier != null) {
        benefit = input.quote.subtotal * (tier.percentOff / 100);
      }
    }

    // Aplicar topes
    final limits = promo.limits;
    if (limits.maxDiscountAmount != null && benefit > limits.maxDiscountAmount!) {
      benefit = limits.maxDiscountAmount!;
    }
    if (limits.maxDiscountPercent != null) {
      final maxByPercent = input.quote.subtotal * (limits.maxDiscountPercent! / 100);
      if (benefit > maxByPercent) {
        benefit = maxByPercent;
      }
    }

    return benefit;
  }

  /// Calcula el total para un conjunto de categorías
  double _calculateCategoryTotal(List<String> categories, Map<String, double> categoriesMix) {
    var total = 0.0;
    for (final cat in categories) {
      total += categoriesMix[cat] ?? 0;
    }
    return total;
  }

  /// Calcula los resultados finales
  PromotionResult _calculateResults(
    List<Promotion> applicablePromos,
    PromotionInput input,
    _DerivedData derived,
  ) {
    var discountTotal = 0.0;
    final appliedDetails = <AppliedPromotion>[];
    final nonMonetaryBenefits = <FreeService>[];
    final reasons = <String>[];

    for (final promo in applicablePromos) {
      var promoDiscount = 0.0;
      double? appliedPercent;

      final benefits = promo.benefits;

      // Calcular descuento porcentual
      if (benefits.percentOff != null) {
        var baseForPercent = input.quote.subtotal;
        if (benefits.percentOffCategories != null && benefits.percentOffCategories!.isNotEmpty) {
          baseForPercent = _calculateCategoryTotal(
            benefits.percentOffCategories!,
            derived.categoriesMix,
          );
        }
        promoDiscount = baseForPercent * (benefits.percentOff! / 100);
        appliedPercent = benefits.percentOff;
      }

      // Calcular descuento fijo
      if (benefits.amountOff != null) {
        promoDiscount += benefits.amountOff!;
      }

      // Calcular descuento por volumen
      if (benefits.volumeDiscount != null) {
        final tier = benefits.volumeDiscount!.getApplicableTier(derived.totalQty);
        if (tier != null) {
          promoDiscount = input.quote.subtotal * (tier.percentOff / 100);
          appliedPercent = tier.percentOff;
        }
      }

      // Aplicar topes (protección de margen)
      final limits = promo.limits;
      if (limits.maxDiscountAmount != null && promoDiscount > limits.maxDiscountAmount!) {
        promoDiscount = limits.maxDiscountAmount!;
      }
      if (limits.maxDiscountPercent != null) {
        final maxByPercent = input.quote.subtotal * (limits.maxDiscountPercent! / 100);
        if (promoDiscount > maxByPercent) {
          promoDiscount = maxByPercent;
        }
      }

      // Acumular descuento monetario
      discountTotal += promoDiscount;

      // Procesar beneficios no monetarios
      if (benefits.freeServices != null) {
        nonMonetaryBenefits.addAll(benefits.freeServices!);
      }

      // Generar razón de auditoría
      final reason = _interpolateTemplate(
        promo.audit.reasonTemplate,
        input,
        derived,
        promoDiscount,
        appliedPercent,
      );
      reasons.add(reason);

      // Agregar detalle de promoción aplicada
      appliedDetails.add(AppliedPromotion(
        promoId: promo.id,
        name: promo.name,
        discountAmount: promoDiscount,
        discountPercent: input.quote.subtotal > 0
            ? (promoDiscount / input.quote.subtotal) * 100
            : 0,
        reason: reason,
        messageTemplate: benefits.messageTemplate,
      ));
    }

    // Calcular totales finales
    final finalSubtotal = input.quote.subtotal - discountTotal;

    // Recalcular impuesto sobre subtotal con descuento
    final taxRate = input.quote.subtotal > 0
        ? input.quote.tax / input.quote.subtotal
        : 0.0;
    final finalTax = finalSubtotal * taxRate;
    final finalTotal = finalSubtotal + finalTax;

    // Valor total de beneficios no monetarios
    final nonMonetaryValue = nonMonetaryBenefits.fold<double>(
      0,
      (sum, b) => sum + b.estimatedValue,
    );

    return PromotionResult(
      appliedPromotions: appliedDetails,
      discountTotal: discountTotal,
      discountPercent: input.quote.subtotal > 0
          ? (discountTotal / input.quote.subtotal) * 100
          : 0,
      nonMonetaryBenefits: nonMonetaryBenefits,
      nonMonetaryValue: nonMonetaryValue,
      finalSubtotal: finalSubtotal,
      finalTax: finalTax,
      finalTotal: finalTotal,
      originalTotal: input.quote.total,
      savings: (input.quote.total - finalTotal) + nonMonetaryValue,
      reasons: reasons,
      breakdown: DiscountBreakdown(
        byPromo: appliedDetails,
        summary: DiscountBreakdownSummary(
          monetaryDiscount: discountTotal,
          nonMonetaryValue: nonMonetaryValue,
          totalBenefit: discountTotal + nonMonetaryValue,
        ),
      ),
      evaluatedAt: _evaluationDate,
    );
  }

  /// Interpola variables en el template de razón
  String _interpolateTemplate(
    String template,
    PromotionInput input,
    _DerivedData derived,
    double discountAmount,
    double? percentOff,
  ) {
    var result = template;

    final replacements = {
      '{segment}': input.client.segment,
      '{subtotal}': input.quote.subtotal.toStringAsFixed(2),
      '{total}': input.quote.total.toStringAsFixed(2),
      '{qty}': derived.totalQty.toString(),
      '{categoriesCount}': derived.categoriesPresent.length.toString(),
      '{percent}': (percentOff ?? 0).toStringAsFixed(1),
      '{amount}': discountAmount.toStringAsFixed(2),
      '{season}': input.context.season ?? 'N/A',
      '{channel}': input.context.channel ?? 'N/A',
      '{paymentMethod}': input.context.paymentMethod ?? 'N/A',
    };

    replacements.forEach((key, value) {
      result = result.replaceAll(key, value);
    });

    return result;
  }
}

/// Datos derivados de la cotización para evitar recálculos
class _DerivedData {
  final Map<String, double> categoriesMix;
  final List<String> categoriesPresent;
  final int totalQty;

  _DerivedData({
    required this.categoriesMix,
    required this.categoriesPresent,
    required this.totalQty,
  });

  factory _DerivedData.from(PromotionInput input) {
    final categoriesMix = input.quote.categoriesMix;
    return _DerivedData(
      categoriesMix: categoriesMix,
      categoriesPresent: categoriesMix.keys.toList(),
      totalQty: input.quote.totalQty,
    );
  }
}
