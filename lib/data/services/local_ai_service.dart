/// Servicio de IA Local (GPT4All u otro LLM local)
/// STUB: Preparado para conectar con API compatible OpenAI
///
/// Para conectar en producción:
/// 1. Instalar GPT4All (https://gpt4all.io) o similar
/// 2. Habilitar el servidor API local (puerto 4891 por defecto)
/// 3. Seleccionar el modelo deseado en GPT4All
/// 4. Configurar endpoint en Settings de la app
///
/// Alternativas soportadas:
/// - GPT4All (localhost:4891)
/// - Ollama (localhost:11434)
/// - LM Studio (localhost:1234)
/// - Cualquier API compatible con OpenAI
library;

import '../../domain/entities/client.dart';
import '../../domain/entities/quote.dart';

/// Resultado de generación de IA
class AiResult {
  final bool success;
  final String? text;
  final String? error;
  final int? tokensUsed;

  const AiResult({
    required this.success,
    this.text,
    this.error,
    this.tokensUsed,
  });

  factory AiResult.error(String message) => AiResult(
        success: false,
        error: message,
      );

  factory AiResult.success(String text, {int? tokensUsed}) => AiResult(
        success: true,
        text: text,
        tokensUsed: tokensUsed,
      );
}

/// Modelos disponibles comúnmente en GPT4All
class LocalAiModel {
  final String id;
  final String name;
  final String description;

  const LocalAiModel({
    required this.id,
    required this.name,
    required this.description,
  });

  static const List<LocalAiModel> commonModels = [
    LocalAiModel(
      id: 'mistral-7b-instruct',
      name: 'Mistral 7B Instruct',
      description: 'Modelo rápido y eficiente para tareas generales',
    ),
    LocalAiModel(
      id: 'llama-2-7b-chat',
      name: 'Llama 2 7B Chat',
      description: 'Modelo de Meta optimizado para conversación',
    ),
    LocalAiModel(
      id: 'orca-mini-3b',
      name: 'Orca Mini 3B',
      description: 'Modelo ligero para equipos con recursos limitados',
    ),
    LocalAiModel(
      id: 'nous-hermes-13b',
      name: 'Nous Hermes 13B',
      description: 'Modelo más grande para tareas complejas',
    ),
  ];
}

class LocalAiService {
  final String _endpoint;
  final String _model;

  LocalAiService({
    String endpoint = 'http://localhost:4891/v1',
    String model = 'mistral-7b-instruct',
  })  : _endpoint = endpoint,
        _model = model;

  String get endpoint => _endpoint;
  String get model => _model;

  /// Genera texto promocional para una cotización
  /// STUB: Retorna texto de ejemplo sin llamar al LLM
  Future<AiResult> suggestPromotionText(Quote quote, Client client) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // En producción, haría POST a:
    // $_endpoint/chat/completions
    // Con body:
    // {
    //   "model": "$_model",
    //   "messages": [
    //     {
    //       "role": "system",
    //       "content": "Eres un asistente de ventas de FAMAQ, empresa de implementos agrícolas."
    //     },
    //     {
    //       "role": "user",
    //       "content": "Genera un texto promocional breve para ${client.name} de ${client.company}
    //                   que está cotizando productos por \$${quote.total}.
    //                   El cliente pertenece al segmento ${client.segment.displayName}."
    //     }
    //   ],
    //   "max_tokens": 150,
    //   "temperature": 0.7
    // }

    // STUB: Retornar texto de ejemplo
    final promotionText = '''
Estimado ${client.name},

Gracias por su interés en los productos FAMAQ. Como cliente ${client.segment.displayName},
le ofrecemos condiciones especiales en su cotización ${quote.folio}.

Contamos con financiamiento flexible y garantía extendida en toda nuestra línea de
implementos agrícolas. ¡Contáctenos para conocer más detalles!

Atentamente,
Equipo FAMAQ
''';

    return AiResult.success(promotionText.trim(), tokensUsed: 120);
  }

  /// Genera una carta de presentación para la cotización
  /// STUB: Retorna texto de ejemplo
  Future<AiResult> generateQuoteCoverLetter(
    Quote quote,
    Client client, {
    String? additionalContext,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1000));

    // En producción: POST a $_endpoint/chat/completions

    final coverLetter = '''
${client.company ?? client.name}
Att. ${client.name}

Asunto: Cotización ${quote.folio} - Implementos Agrícolas FAMAQ

Estimado cliente,

En respuesta a su amable solicitud, nos permitimos presentar la cotización de
${quote.totalItems} producto(s) por un total de \$${quote.total.toStringAsFixed(2)} MXN.

Nuestros implementos agrícolas están diseñados con la más alta calidad y tecnología
para maximizar la productividad en el campo mexicano.

Beneficios de elegir FAMAQ:
• Garantía de fábrica de 1 año
• Servicio técnico especializado
• Refacciones disponibles
• Demostraciones en campo

Esta cotización tiene una vigencia de ${quote.validityDays} días.
Quedamos atentos a sus comentarios.

Cordialmente,
FAMAQ - Implementos Agrícolas
''';

    return AiResult.success(coverLetter.trim(), tokensUsed: 200);
  }

  /// Responde a un prompt genérico
  /// STUB: Retorna respuesta simulada
  Future<AiResult> chat(String prompt) async {
    await Future.delayed(const Duration(milliseconds: 600));

    // En producción: POST a $_endpoint/chat/completions

    return AiResult.success(
      '[Respuesta simulada de IA Local]\n\n'
      'Tu consulta fue: "$prompt"\n\n'
      'Para obtener respuestas reales, configura un servidor LLM local '
      '(GPT4All, Ollama, etc.) y verifica que esté corriendo en $_endpoint',
      tokensUsed: 50,
    );
  }

  /// Prueba la conexión con el servidor de IA
  /// STUB: Simula una prueba de conexión
  Future<AiResult> testConnection() async {
    await Future.delayed(const Duration(milliseconds: 500));

    // En producción, haría GET a:
    // $_endpoint/models
    // Para verificar que el servidor responde

    return AiResult.success(
      'Conexión simulada exitosa.\n'
      'Endpoint: $_endpoint\n'
      'Modelo: $_model\n\n'
      'En producción, verificaría que el servidor LLM esté activo.',
      tokensUsed: 0,
    );
  }

  /// Obtiene lista de modelos disponibles
  /// STUB: Retorna lista estática
  Future<List<LocalAiModel>> getAvailableModels() async {
    await Future.delayed(const Duration(milliseconds: 300));

    // En producción, haría GET a $_endpoint/models

    return LocalAiModel.commonModels;
  }
}
