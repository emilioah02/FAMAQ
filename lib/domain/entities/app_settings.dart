/// Configuración de la aplicación FAMAQ
/// Maneja toggles de integraciones y preferencias
library;

class AppSettings {
  // Firebase
  final bool useFirebase;
  final bool isFirebaseConfigured;

  // Notion
  final bool useNotion;
  final String? notionToken;
  final String? notionDatabaseId;

  // n8n
  final bool useN8n;
  final String n8nWebhookUrl;

  // IA Local (GPT4All)
  final bool useLocalAi;
  final String localAiEndpoint;
  final String localAiModel;

  // General
  final String companyName;
  final String companyPhone;
  final String companyEmail;
  final String companyAddress;
  final double defaultTaxRate;
  final int defaultQuoteValidityDays;
  final String currency;

  const AppSettings({
    this.useFirebase = false,
    this.isFirebaseConfigured = false,
    this.useNotion = false,
    this.notionToken,
    this.notionDatabaseId,
    this.useN8n = false,
    this.n8nWebhookUrl = 'http://localhost:5678/webhook/famaq',
    this.useLocalAi = false,
    this.localAiEndpoint = 'http://localhost:4891/v1',
    this.localAiModel = 'mistral-7b-instruct',
    this.companyName = 'FAMAQ',
    this.companyPhone = '+52 (XXX) XXX-XXXX',
    this.companyEmail = 'ventas@famaq.com.mx',
    this.companyAddress = 'México',
    this.defaultTaxRate = 16.0,
    this.defaultQuoteValidityDays = 30,
    this.currency = 'MXN',
  });

  bool get isLocalOnlyMode => !useFirebase;
  bool get hasNotionCredentials =>
      notionToken != null &&
      notionToken!.isNotEmpty &&
      notionDatabaseId != null &&
      notionDatabaseId!.isNotEmpty;

  AppSettings copyWith({
    bool? useFirebase,
    bool? isFirebaseConfigured,
    bool? useNotion,
    String? notionToken,
    String? notionDatabaseId,
    bool? useN8n,
    String? n8nWebhookUrl,
    bool? useLocalAi,
    String? localAiEndpoint,
    String? localAiModel,
    String? companyName,
    String? companyPhone,
    String? companyEmail,
    String? companyAddress,
    double? defaultTaxRate,
    int? defaultQuoteValidityDays,
    String? currency,
  }) {
    return AppSettings(
      useFirebase: useFirebase ?? this.useFirebase,
      isFirebaseConfigured: isFirebaseConfigured ?? this.isFirebaseConfigured,
      useNotion: useNotion ?? this.useNotion,
      notionToken: notionToken ?? this.notionToken,
      notionDatabaseId: notionDatabaseId ?? this.notionDatabaseId,
      useN8n: useN8n ?? this.useN8n,
      n8nWebhookUrl: n8nWebhookUrl ?? this.n8nWebhookUrl,
      useLocalAi: useLocalAi ?? this.useLocalAi,
      localAiEndpoint: localAiEndpoint ?? this.localAiEndpoint,
      localAiModel: localAiModel ?? this.localAiModel,
      companyName: companyName ?? this.companyName,
      companyPhone: companyPhone ?? this.companyPhone,
      companyEmail: companyEmail ?? this.companyEmail,
      companyAddress: companyAddress ?? this.companyAddress,
      defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
      defaultQuoteValidityDays:
          defaultQuoteValidityDays ?? this.defaultQuoteValidityDays,
      currency: currency ?? this.currency,
    );
  }

  Map<String, dynamic> toJson() => {
        'useFirebase': useFirebase,
        'isFirebaseConfigured': isFirebaseConfigured,
        'useNotion': useNotion,
        'notionToken': notionToken,
        'notionDatabaseId': notionDatabaseId,
        'useN8n': useN8n,
        'n8nWebhookUrl': n8nWebhookUrl,
        'useLocalAi': useLocalAi,
        'localAiEndpoint': localAiEndpoint,
        'localAiModel': localAiModel,
        'companyName': companyName,
        'companyPhone': companyPhone,
        'companyEmail': companyEmail,
        'companyAddress': companyAddress,
        'defaultTaxRate': defaultTaxRate,
        'defaultQuoteValidityDays': defaultQuoteValidityDays,
        'currency': currency,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        useFirebase: json['useFirebase'] as bool? ?? false,
        isFirebaseConfigured: json['isFirebaseConfigured'] as bool? ?? false,
        useNotion: json['useNotion'] as bool? ?? false,
        notionToken: json['notionToken'] as String?,
        notionDatabaseId: json['notionDatabaseId'] as String?,
        useN8n: json['useN8n'] as bool? ?? false,
        n8nWebhookUrl: json['n8nWebhookUrl'] as String? ??
            'http://localhost:5678/webhook/famaq',
        useLocalAi: json['useLocalAi'] as bool? ?? false,
        localAiEndpoint:
            json['localAiEndpoint'] as String? ?? 'http://localhost:4891/v1',
        localAiModel: json['localAiModel'] as String? ?? 'mistral-7b-instruct',
        companyName: json['companyName'] as String? ?? 'FAMAQ',
        companyPhone: json['companyPhone'] as String? ?? '+52 (XXX) XXX-XXXX',
        companyEmail: json['companyEmail'] as String? ?? 'ventas@famaq.com.mx',
        companyAddress: json['companyAddress'] as String? ?? 'México',
        defaultTaxRate: (json['defaultTaxRate'] as num?)?.toDouble() ?? 16.0,
        defaultQuoteValidityDays:
            json['defaultQuoteValidityDays'] as int? ?? 30,
        currency: json['currency'] as String? ?? 'MXN',
      );
}
