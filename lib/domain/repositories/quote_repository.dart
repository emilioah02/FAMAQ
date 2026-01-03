/// Interfaz del repositorio de Cotizaciones
/// Define el contrato para operaciones de cotizaciones FAMAQ
library;

import '../entities/quote.dart';

abstract class QuoteRepository {
  /// Obtiene todas las cotizaciones
  Future<List<Quote>> getAll();

  /// Obtiene una cotización por ID
  Future<Quote?> getById(String id);

  /// Obtiene cotizaciones por folio
  Future<Quote?> getByFolio(String folio);

  /// Obtiene cotizaciones de un cliente
  Future<List<Quote>> getByClient(String clientId);

  /// Obtiene cotizaciones por estado
  Future<List<Quote>> getByStatus(QuoteStatus status);

  /// Busca cotizaciones por folio o nombre de cliente
  Future<List<Quote>> search(String query);

  /// Crea una nueva cotización
  Future<Quote> create(Quote quote);

  /// Actualiza una cotización existente
  Future<Quote> update(Quote quote);

  /// Elimina una cotización (soft delete o hard delete según implementación)
  Future<void> delete(String id);

  /// Cambia el estado de una cotización
  Future<Quote> updateStatus(String id, QuoteStatus newStatus);

  /// Obtiene las cotizaciones más recientes
  Future<List<Quote>> getRecent({int limit = 5});

  /// Genera el siguiente folio disponible
  Future<String> generateNextFolio();

  /// Obtiene estadísticas de cotizaciones
  Future<QuoteStats> getStats();

  /// Sincroniza cotizaciones locales con el servidor
  Future<void> syncToCloud();

  /// Stream de todas las cotizaciones
  Stream<List<Quote>> watchAll();

  /// Stream de cotizaciones por cliente
  Stream<List<Quote>> watchByClient(String clientId);
}

/// Estadísticas de cotizaciones para el dashboard
class QuoteStats {
  final int totalQuotes;
  final int draftCount;
  final int sentCount;
  final int acceptedCount;
  final int rejectedCount;
  final double totalAmount;
  final double acceptedAmount;
  final double conversionRate;

  const QuoteStats({
    this.totalQuotes = 0,
    this.draftCount = 0,
    this.sentCount = 0,
    this.acceptedCount = 0,
    this.rejectedCount = 0,
    this.totalAmount = 0,
    this.acceptedAmount = 0,
    this.conversionRate = 0,
  });
}
