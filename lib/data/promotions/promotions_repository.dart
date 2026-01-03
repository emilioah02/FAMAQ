/// Motor de Promociones FAMAQ - Repositorio de Datos
/// Versión: 1.0
///
/// Este repositorio carga las reglas de promoción desde JSON
/// y proporciona acceso al motor de evaluación.

import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

import '../../domain/promotions/promotion_models.dart';
import '../../domain/promotions/promotion_engine.dart';

/// Repositorio para cargar y gestionar promociones
///
/// Uso típico:
/// ```dart
/// final repo = PromotionsRepository();
/// await repo.loadFromAsset('assets/rules/promotions.json');
/// final result = repo.evaluate(input);
/// ```
class PromotionsRepository {
  List<Promotion>? _promotions;
  Map<String, dynamic>? _metadata;
  PromotionEngine? _engine;

  /// Indica si las promociones han sido cargadas
  bool get isLoaded => _promotions != null;

  /// Metadata del archivo de reglas
  Map<String, dynamic>? get metadata => _metadata;

  /// Lista de promociones cargadas
  List<Promotion> get promotions => _promotions ?? [];

  /// Carga promociones desde un asset de Flutter
  ///
  /// [assetPath] Ruta al archivo JSON, ej: 'assets/rules/promotions.json'
  Future<void> loadFromAsset(String assetPath) async {
    final jsonString = await rootBundle.loadString(assetPath);
    loadFromString(jsonString);
  }

  /// Carga promociones desde un string JSON
  ///
  /// Útil para cargar desde otras fuentes (API, archivo local, etc.)
  void loadFromString(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    loadFromJson(json);
  }

  /// Carga promociones desde un Map JSON ya parseado
  void loadFromJson(Map<String, dynamic> json) {
    final file = PromotionsFile.fromJson(json);
    _metadata = file.metadata;
    _promotions = file.promotions;
    _engine = null; // Reset engine para forzar recreación
  }

  /// Obtiene el motor de evaluación
  ///
  /// [evaluationDate] Fecha para evaluar vigencias (default: ahora)
  PromotionEngine getEngine({DateTime? evaluationDate}) {
    if (_promotions == null) {
      throw StateError(
        'Promociones no cargadas. Llama a loadFromAsset() o loadFromString() primero.',
      );
    }

    // Cachear engine si no hay fecha específica
    if (evaluationDate == null) {
      _engine ??= PromotionEngine(promotions: _promotions!);
      return _engine!;
    }

    // Crear engine con fecha específica
    return PromotionEngine(
      promotions: _promotions!,
      evaluationDate: evaluationDate,
    );
  }

  /// Evalúa promociones para un input dado
  ///
  /// Shortcut para getEngine().evaluate(input)
  PromotionResult evaluate(
    PromotionInput input, {
    DateTime? evaluationDate,
  }) {
    return getEngine(evaluationDate: evaluationDate).evaluate(input);
  }

  /// Filtra promociones por segmento
  List<Promotion> getPromotionsBySegment(String segment) {
    return promotions.where((p) {
      final segments = p.conditions.segments;
      final excluded = p.conditions.segmentsExclude;

      if (excluded != null && excluded.contains(segment)) {
        return false;
      }

      if (segments == null || segments.isEmpty) {
        return true; // Aplica a todos
      }

      return segments.contains(segment);
    }).toList();
  }

  /// Filtra promociones activas y vigentes
  List<Promotion> getActivePromotions({DateTime? date}) {
    final checkDate = date ?? DateTime.now();
    return promotions
        .where((p) => p.active)
        .where((p) => p.validity.isValidOn(checkDate))
        .toList();
  }

  /// Obtiene promoción por ID
  Promotion? getPromotionById(String id) {
    try {
      return promotions.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}

/// Versión singleton del repositorio para uso global
class PromotionsService {
  static final PromotionsService _instance = PromotionsService._internal();
  factory PromotionsService() => _instance;
  PromotionsService._internal();

  final _repository = PromotionsRepository();

  /// Inicializa el servicio cargando promociones desde asset
  Future<void> initialize({
    String assetPath = 'assets/rules/promotions.json',
  }) async {
    await _repository.loadFromAsset(assetPath);
  }

  /// Inicializa desde JSON string (para tests o fuentes alternativas)
  void initializeFromString(String jsonString) {
    _repository.loadFromString(jsonString);
  }

  /// Evalúa promociones
  PromotionResult evaluate(PromotionInput input) {
    return _repository.evaluate(input);
  }

  /// Acceso al repositorio subyacente
  PromotionsRepository get repository => _repository;
}
