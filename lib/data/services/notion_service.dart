/// Servicio de integración con Notion
/// Conecta con la API real de Notion para sincronizar clientes y cotizaciones
library;

import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../domain/entities/client.dart';

/// Resultado de operaciones de Notion
class NotionResult {
  final bool success;
  final String? message;
  final String? pageId;
  final Map<String, dynamic>? data;

  const NotionResult({
    required this.success,
    this.message,
    this.pageId,
    this.data,
  });

  factory NotionResult.error(String message) => NotionResult(
        success: false,
        message: message,
      );

  factory NotionResult.success({String? pageId, Map<String, dynamic>? data}) =>
      NotionResult(
        success: true,
        pageId: pageId,
        data: data,
      );
}

/// Promoción obtenida desde Notion
class NotionPromotion {
  final String id;
  final String title;
  final String description;
  final double? discountPercent;
  final List<String> applicableSegments;
  final DateTime? validUntil;

  const NotionPromotion({
    required this.id,
    required this.title,
    required this.description,
    this.discountPercent,
    this.applicableSegments = const [],
    this.validUntil,
  });
}

class NotionService {
  final String? _token;
  final String? _databaseId;

  static const String _baseUrl = 'https://api.notion.com/v1';
  static const String _notionVersion = '2022-06-28';

  NotionService({
    String? token,
    String? databaseId,
  })  : _token = token,
        _databaseId = databaseId;

  bool get isConfigured =>
      _token != null &&
      _token.isNotEmpty &&
      _databaseId != null &&
      _databaseId.isNotEmpty;

  /// Headers comunes para todas las peticiones a Notion
  Map<String, String> get _headers => {
        'Authorization': 'Bearer $_token',
        'Notion-Version': _notionVersion,
        'Content-Type': 'application/json',
      };

  /// Sincroniza/crea un cliente en la base de datos de Notion
  Future<NotionResult> upsertClient(Client client) async {
    if (!isConfigured) {
      return NotionResult.error('Notion no está configurado');
    }

    try {
      final body = jsonEncode({
        'parent': {'database_id': _databaseId},
        'properties': {
          'Nombre': {
            'title': [
              {
                'text': {'content': client.name}
              }
            ]
          },
          'Empresa': {
            'rich_text': [
              {
                'text': {'content': client.company ?? ''}
              }
            ]
          },
          'Email': {'email': client.email},
          'Teléfono': {'phone_number': client.phone},
          'Segmento': {
            'select': {'name': client.segment.displayName}
          },
          'Dirección': {
            'rich_text': [
              {
                'text': {'content': client.address ?? ''}
              }
            ]
          },
          'Notas': {
            'rich_text': [
              {
                'text': {'content': client.notes ?? ''}
              }
            ]
          },
        },
      });

      final response = await http.post(
        Uri.parse('$_baseUrl/pages'),
        headers: _headers,
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return NotionResult.success(
          pageId: data['id'] as String?,
          data: {
            'synced': true,
            'client_id': client.id,
            'notion_url': data['url'],
          },
        );
      } else {
        final error = jsonDecode(response.body);
        return NotionResult.error(
          'Error ${response.statusCode}: ${error['message'] ?? 'Error desconocido'}',
        );
      }
    } catch (e) {
      return NotionResult.error('Error de conexión: $e');
    }
  }

  /// Obtiene todos los clientes desde Notion
  Future<List<Map<String, dynamic>>> fetchClients() async {
    if (!isConfigured) {
      return [];
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/databases/$_databaseId/query'),
        headers: _headers,
        body: jsonEncode({}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final results = data['results'] as List<dynamic>;

        return results.map((page) {
          final props = page['properties'] as Map<String, dynamic>;
          return {
            'id': page['id'],
            'nombre': _extractTitle(props['Nombre']),
            'empresa': _extractRichText(props['Empresa']),
            'email': _extractEmail(props['Email']),
            'telefono': _extractPhone(props['Teléfono']),
            'segmento': _extractSelect(props['Segmento']),
            'direccion': _extractRichText(props['Dirección']),
            'notas': _extractRichText(props['Notas']),
            'url': page['url'],
          };
        }).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Obtiene promociones aplicables para un segmento de cliente
  Future<List<NotionPromotion>> fetchPromotionsForClient(
    ClientSegment segment,
  ) async {
    if (!isConfigured) {
      return [];
    }

    // Por ahora retornamos promociones de ejemplo
    // TODO: Crear base de datos de promociones en Notion
    return [
      NotionPromotion(
        id: 'promo-001',
        title: 'Descuento Temporada Alta',
        description: 'Aplica 10% en equipos de siembra',
        discountPercent: 10,
        applicableSegments: ['agricultor', 'empresa'],
        validUntil: DateTime.now().add(const Duration(days: 30)),
      ),
      NotionPromotion(
        id: 'promo-002',
        title: 'Promoción Distribuidores',
        description: 'Precio especial por volumen',
        discountPercent: 15,
        applicableSegments: ['distribuidor'],
        validUntil: DateTime.now().add(const Duration(days: 60)),
      ),
    ].where((p) => p.applicableSegments.contains(segment.name)).toList();
  }

  /// Prueba la conexión con Notion
  Future<NotionResult> testConnection() async {
    if (!isConfigured) {
      return NotionResult.error(
        'Notion no está configurado. Ingrese token y database ID.',
      );
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/databases/$_databaseId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final title = _extractTitle(data['title']);

        return NotionResult.success(
          data: {
            'database_title': title.isNotEmpty ? title : 'Base de datos FAMAQ',
            'status': 'connected',
            'id': data['id'],
          },
        );
      } else {
        final error = jsonDecode(response.body);
        return NotionResult.error(
          'Error ${response.statusCode}: ${error['message'] ?? 'No se pudo conectar'}',
        );
      }
    } catch (e) {
      return NotionResult.error('Error de conexión: $e');
    }
  }

  /// Busca un cliente por email en Notion
  Future<Map<String, dynamic>?> findClientByEmail(String email) async {
    if (!isConfigured) return null;

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/databases/$_databaseId/query'),
        headers: _headers,
        body: jsonEncode({
          'filter': {
            'property': 'Email',
            'email': {'equals': email},
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final results = data['results'] as List<dynamic>;

        if (results.isNotEmpty) {
          final page = results.first;
          final props = page['properties'] as Map<String, dynamic>;
          return {
            'id': page['id'],
            'nombre': _extractTitle(props['Nombre']),
            'empresa': _extractRichText(props['Empresa']),
            'email': _extractEmail(props['Email']),
            'telefono': _extractPhone(props['Teléfono']),
            'segmento': _extractSelect(props['Segmento']),
          };
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Helpers para extraer valores de las propiedades de Notion
  String _extractTitle(dynamic prop) {
    if (prop == null) return '';
    if (prop is List) {
      // Para el título de la base de datos
      if (prop.isNotEmpty && prop.first['plain_text'] != null) {
        return prop.first['plain_text'] as String;
      }
    }
    if (prop is Map) {
      final title = prop['title'] as List<dynamic>?;
      if (title != null && title.isNotEmpty) {
        return title.first['plain_text'] as String? ?? '';
      }
    }
    return '';
  }

  String _extractRichText(dynamic prop) {
    if (prop == null) return '';
    final richText = prop['rich_text'] as List<dynamic>?;
    if (richText != null && richText.isNotEmpty) {
      return richText.first['plain_text'] as String? ?? '';
    }
    return '';
  }

  String _extractEmail(dynamic prop) {
    if (prop == null) return '';
    return prop['email'] as String? ?? '';
  }

  String _extractPhone(dynamic prop) {
    if (prop == null) return '';
    return prop['phone_number'] as String? ?? '';
  }

  String _extractSelect(dynamic prop) {
    if (prop == null) return '';
    final select = prop['select'] as Map<String, dynamic>?;
    return select?['name'] as String? ?? '';
  }
}
