/// Servicio de integración con n8n (webhooks locales)
/// STUB: Preparado para enviar eventos a flujos de n8n
///
/// Para conectar en producción:
/// 1. Instalar n8n localmente o usar n8n cloud
/// 2. Crear un workflow con nodo "Webhook"
/// 3. Copiar la URL del webhook y configurar en Settings
/// 4. Diseñar el flujo de automatización deseado
library;

import '../../domain/entities/client.dart';
import '../../domain/entities/quote.dart';

/// Resultado de envío a webhook
class WebhookResult {
  final bool success;
  final int? statusCode;
  final String? message;
  final Map<String, dynamic>? responseData;

  const WebhookResult({
    required this.success,
    this.statusCode,
    this.message,
    this.responseData,
  });

  factory WebhookResult.error(String message) => WebhookResult(
        success: false,
        message: message,
      );

  factory WebhookResult.success({
    int? statusCode,
    Map<String, dynamic>? responseData,
  }) =>
      WebhookResult(
        success: true,
        statusCode: statusCode ?? 200,
        responseData: responseData,
      );
}

class N8nWebhookService {
  final String _baseUrl;

  N8nWebhookService({
    String baseUrl = 'http://localhost:5678/webhook/famaq',
  }) : _baseUrl = baseUrl;

  String get baseUrl => _baseUrl;

  /// Notifica creación de una cotización
  /// STUB: Simula envío sin hacer la llamada real
  Future<WebhookResult> sendQuoteCreated(Quote quote) async {
    // STUB: Simular delay de red
    await Future.delayed(const Duration(milliseconds: 400));

    // En producción, haría POST a:
    // $_baseUrl/quote-created
    // Con body:
    // {
    //   "event": "quote_created",
    //   "timestamp": DateTime.now().toIso8601String(),
    //   "data": {
    //     "quote_id": quote.id,
    //     "folio": quote.folio,
    //     "client": {
    //       "id": quote.client.id,
    //       "name": quote.client.name,
    //       "email": quote.client.email
    //     },
    //     "total": quote.total,
    //     "items_count": quote.items.length,
    //     "status": quote.status.name
    //   }
    // }

    return WebhookResult.success(
      statusCode: 200,
      responseData: {
        'received': true,
        'workflow_triggered': 'quote-notification',
      },
    );
  }

  /// Notifica actualización de estado de cotización
  Future<WebhookResult> sendQuoteStatusChanged(
    Quote quote,
    QuoteStatus previousStatus,
  ) async {
    await Future.delayed(const Duration(milliseconds: 400));

    // En producción: POST a $_baseUrl/quote-status-changed

    return WebhookResult.success(
      statusCode: 200,
      responseData: {
        'received': true,
        'previous_status': previousStatus.name,
        'new_status': quote.status.name,
      },
    );
  }

  /// Notifica creación de un cliente
  /// STUB: Simula envío sin hacer la llamada real
  Future<WebhookResult> sendClientCreated(Client client) async {
    await Future.delayed(const Duration(milliseconds: 400));

    // En producción, haría POST a:
    // $_baseUrl/client-created
    // Con body:
    // {
    //   "event": "client_created",
    //   "timestamp": DateTime.now().toIso8601String(),
    //   "data": {
    //     "client_id": client.id,
    //     "name": client.name,
    //     "company": client.company,
    //     "email": client.email,
    //     "phone": client.phone,
    //     "segment": client.segment.name
    //   }
    // }

    return WebhookResult.success(
      statusCode: 200,
      responseData: {
        'received': true,
        'workflow_triggered': 'client-welcome',
      },
    );
  }

  /// Prueba la conexión con el webhook
  /// STUB: Simula una prueba de conexión
  Future<WebhookResult> testConnection() async {
    await Future.delayed(const Duration(milliseconds: 600));

    // En producción, haría POST a:
    // $_baseUrl/test
    // Con body: { "test": true }

    // STUB: Simular respuesta exitosa
    return WebhookResult.success(
      statusCode: 200,
      responseData: {
        'status': 'ok',
        'message': 'n8n webhook simulado respondiendo correctamente',
        'endpoint': _baseUrl,
      },
    );
  }

  /// Envía un evento genérico al webhook
  Future<WebhookResult> sendEvent(
    String eventType,
    Map<String, dynamic> data,
  ) async {
    await Future.delayed(const Duration(milliseconds: 400));

    // En producción: POST a $_baseUrl/$eventType

    return WebhookResult.success(
      statusCode: 200,
      responseData: {
        'event': eventType,
        'received': true,
      },
    );
  }
}
