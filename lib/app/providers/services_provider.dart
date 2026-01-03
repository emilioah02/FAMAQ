/// Providers de servicios de integración con Riverpod
/// Inyección de dependencias para servicios externos
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/notion_service.dart';
import '../../data/services/n8n_webhook_service.dart';
import '../../data/services/local_ai_service.dart';
import '../../data/services/pdf_service.dart';
import '../../domain/entities/app_settings.dart';
import 'settings_provider.dart';

/// Provider del servicio de Notion
final notionServiceProvider = Provider<NotionService>((ref) {
  final settings = ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
  return NotionService(
    token: settings.notionToken,
    databaseId: settings.notionDatabaseId,
  );
});

/// Provider del servicio de n8n webhooks
final n8nServiceProvider = Provider<N8nWebhookService>((ref) {
  final settings = ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
  return N8nWebhookService(baseUrl: settings.n8nWebhookUrl);
});

/// Provider del servicio de IA local
final localAiServiceProvider = Provider<LocalAiService>((ref) {
  final settings = ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
  return LocalAiService(
    endpoint: settings.localAiEndpoint,
    model: settings.localAiModel,
  );
});

/// Provider del servicio de PDF
final pdfServiceProvider = Provider<PdfService>((ref) {
  return PdfService();
});
