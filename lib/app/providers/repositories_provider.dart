/// Providers de repositorios con Riverpod
/// Inyección de dependencias para acceso a datos
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/local_client_repository.dart';
import '../../data/local/local_product_repository.dart';
import '../../data/local/local_quote_repository.dart';
import '../../data/local/local_settings_repository.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/repositories/quote_repository.dart';
import '../../domain/repositories/settings_repository.dart';

/// Provider del repositorio de clientes
final clientRepositoryProvider = Provider<ClientRepository>((ref) {
  return LocalClientRepository();
});

/// Provider del repositorio de productos
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return LocalProductRepository();
});

/// Provider del repositorio de cotizaciones
final quoteRepositoryProvider = Provider<QuoteRepository>((ref) {
  return LocalQuoteRepository();
});

/// Provider de cotizaciones recientes (reactivo)
final recentQuotesProvider = FutureProvider.autoDispose.family<List<dynamic>, int>((ref, limit) async {
  final repo = ref.watch(quoteRepositoryProvider);
  return repo.getRecent(limit: limit);
});

/// Provider de clientes recientes (reactivo)
final recentClientsProvider = FutureProvider.autoDispose.family<List<dynamic>, int>((ref, limit) async {
  final repo = ref.watch(clientRepositoryProvider);
  return repo.getRecent(limit: limit);
});

/// Provider del repositorio de configuración
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return LocalSettingsRepository();
});
