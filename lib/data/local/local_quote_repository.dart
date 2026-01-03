/// Implementación local del repositorio de cotizaciones
/// Almacena datos en memoria para MVP
library;

import 'dart:async';
import '../../domain/entities/quote.dart';
import '../../domain/repositories/quote_repository.dart';

class LocalQuoteRepository implements QuoteRepository {
  final List<Quote> _quotes = [];
  final _controller = StreamController<List<Quote>>.broadcast();
  int _folioCounter = 1;

  LocalQuoteRepository();

  void _notifyListeners() {
    _controller.add(List.unmodifiable(_quotes));
  }

  @override
  Future<List<Quote>> getAll() async {
    return List.unmodifiable(_quotes);
  }

  @override
  Future<Quote?> getById(String id) async {
    try {
      return _quotes.firstWhere((q) => q.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Quote?> getByFolio(String folio) async {
    try {
      return _quotes.firstWhere((q) => q.folio == folio);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<Quote>> getByClient(String clientId) async {
    return _quotes.where((q) => q.client.id == clientId).toList();
  }

  @override
  Future<List<Quote>> getByStatus(QuoteStatus status) async {
    return _quotes.where((q) => q.status == status).toList();
  }

  @override
  Future<List<Quote>> search(String query) async {
    final lowerQuery = query.toLowerCase();
    return _quotes.where((q) {
      return q.folio.toLowerCase().contains(lowerQuery) ||
          q.client.name.toLowerCase().contains(lowerQuery) ||
          (q.client.company?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  @override
  Future<Quote> create(Quote quote) async {
    final folio = await generateNextFolio();
    final newQuote = quote.copyWith(
      id: 'quote-${DateTime.now().millisecondsSinceEpoch}',
      folio: folio,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _quotes.add(newQuote);
    _notifyListeners();
    return newQuote;
  }

  @override
  Future<Quote> update(Quote quote) async {
    final index = _quotes.indexWhere((q) => q.id == quote.id);
    if (index == -1) {
      throw Exception('Cotización no encontrada: ${quote.id}');
    }
    final updated = quote.copyWith(updatedAt: DateTime.now());
    _quotes[index] = updated;
    _notifyListeners();
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    _quotes.removeWhere((q) => q.id == id);
    _notifyListeners();
  }

  @override
  Future<Quote> updateStatus(String id, QuoteStatus newStatus) async {
    final quote = await getById(id);
    if (quote == null) {
      throw Exception('Cotización no encontrada: $id');
    }
    final updated = quote.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
      sentAt: newStatus == QuoteStatus.sent ? DateTime.now() : quote.sentAt,
    );
    return update(updated);
  }

  @override
  Future<List<Quote>> getRecent({int limit = 5}) async {
    final sorted = List<Quote>.from(_quotes)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sorted.take(limit).toList();
  }

  @override
  Future<String> generateNextFolio() async {
    final year = DateTime.now().year;
    final folio = 'FAM-$year-${_folioCounter.toString().padLeft(4, '0')}';
    _folioCounter++;
    return folio;
  }

  @override
  Future<QuoteStats> getStats() async {
    final drafts = _quotes.where((q) => q.status == QuoteStatus.draft).length;
    final sent = _quotes.where((q) => q.status == QuoteStatus.sent).length;
    final accepted =
        _quotes.where((q) => q.status == QuoteStatus.accepted).length;
    final rejected =
        _quotes.where((q) => q.status == QuoteStatus.rejected).length;

    final totalAmount = _quotes.fold<double>(0, (sum, q) => sum + q.total);
    final acceptedAmount = _quotes
        .where((q) => q.status == QuoteStatus.accepted)
        .fold<double>(0, (sum, q) => sum + q.total);

    final finalized = accepted + rejected;
    final conversionRate = finalized > 0 ? accepted / finalized : 0.0;

    return QuoteStats(
      totalQuotes: _quotes.length,
      draftCount: drafts,
      sentCount: sent,
      acceptedCount: accepted,
      rejectedCount: rejected,
      totalAmount: totalAmount,
      acceptedAmount: acceptedAmount,
      conversionRate: conversionRate,
    );
  }

  @override
  Future<void> syncToCloud() async {
    // Stub: En producción, sincronizaría con Firestore
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Stream<List<Quote>> watchAll() => _controller.stream;

  @override
  Stream<List<Quote>> watchByClient(String clientId) {
    return _controller.stream
        .map((quotes) => quotes.where((q) => q.client.id == clientId).toList());
  }

  void dispose() {
    _controller.close();
  }
}
