/// Pantalla de configuración de integraciones
/// Firebase, Notion, n8n
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/settings_provider.dart';
import '../../../app/providers/services_provider.dart';
import '../../../app/theme/app_theme.dart';

class IntegrationsScreen extends ConsumerStatefulWidget {
  const IntegrationsScreen({super.key});

  @override
  ConsumerState<IntegrationsScreen> createState() => _IntegrationsScreenState();
}

class _IntegrationsScreenState extends ConsumerState<IntegrationsScreen> {
  final _notionTokenController = TextEditingController();
  final _notionDbController = TextEditingController();
  final _n8nUrlController = TextEditingController();
  bool _testingNotion = false;
  bool _testingN8n = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    final settings = ref.read(settingsNotifierProvider);
    _notionTokenController.text = settings.notionToken ?? '';
    _notionDbController.text = settings.notionDatabaseId ?? '';
    _n8nUrlController.text = settings.n8nWebhookUrl;
  }

  @override
  void dispose() {
    _notionTokenController.dispose();
    _notionDbController.dispose();
    _n8nUrlController.dispose();
    super.dispose();
  }

  Future<void> _testNotionConnection() async {
    setState(() => _testingNotion = true);
    try {
      final notionService = ref.read(notionServiceProvider);
      final result = await notionService.testConnection();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.success
                  ? 'Conexión exitosa con Notion'
                  : 'Error: ${result.message}',
            ),
            backgroundColor: result.success ? Colors.green : Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _testingNotion = false);
      }
    }
  }

  Future<void> _testN8nConnection() async {
    setState(() => _testingN8n = true);
    try {
      final n8nService = ref.read(n8nServiceProvider);
      final result = await n8nService.testConnection();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.success
                  ? 'Conexión exitosa con n8n'
                  : 'Error: ${result.message}',
            ),
            backgroundColor: result.success ? Colors.green : Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _testingN8n = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsNotifierProvider);
    final settingsNotifier = ref.read(settingsNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Integraciones'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Firebase
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child:
                            const Icon(Icons.cloud, color: Colors.orange),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Firebase',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Autenticación y base de datos en la nube',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: settings.useFirebase,
                        onChanged: (value) {
                          settingsNotifier.toggleFirebase(value);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            size: 20, color: Colors.amber[800]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Requiere configurar firebase_options.dart. '
                            'Consulta la documentación de Firebase.',
                            style: TextStyle(
                                fontSize: 12, color: Colors.amber[900]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Notion
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.table_chart, color: Colors.black87),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notion',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Sincronizar clientes y promociones',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: settings.useNotion,
                        onChanged: (value) {
                          settingsNotifier.toggleNotion(value);
                        },
                      ),
                    ],
                  ),
                  if (settings.useNotion) ...[
                    const SizedBox(height: 16),
                    TextField(
                      controller: _notionTokenController,
                      decoration: const InputDecoration(
                        labelText: 'Integration Token',
                        hintText: 'secret_...',
                        prefixIcon: Icon(Icons.key),
                      ),
                      obscureText: true,
                      onChanged: (value) {
                        settingsNotifier.updateNotionCredentials(
                          value,
                          _notionDbController.text,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notionDbController,
                      decoration: const InputDecoration(
                        labelText: 'Database ID',
                        hintText: 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx',
                        prefixIcon: Icon(Icons.storage),
                      ),
                      onChanged: (value) {
                        settingsNotifier.updateNotionCredentials(
                          _notionTokenController.text,
                          value,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _testingNotion ? null : _testNotionConnection,
                      icon: _testingNotion
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.wifi_tethering),
                      label: const Text('Probar Conexión'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // n8n
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: FamaqColors.secondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.webhook,
                            color: FamaqColors.secondary),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'n8n Webhooks',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Automatizaciones locales',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: settings.useN8n,
                        onChanged: (value) {
                          settingsNotifier.toggleN8n(value);
                        },
                      ),
                    ],
                  ),
                  if (settings.useN8n) ...[
                    const SizedBox(height: 16),
                    TextField(
                      controller: _n8nUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Webhook URL Base',
                        hintText: 'http://localhost:5678/webhook/famaq',
                        prefixIcon: Icon(Icons.link),
                      ),
                      onChanged: (value) {
                        settingsNotifier.updateN8nUrl(value);
                      },
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _testingN8n ? null : _testN8nConnection,
                      icon: _testingN8n
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.wifi_tethering),
                      label: const Text('Probar Conexión'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Nota informativa
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[100]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Modo Local-Only',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Esta plantilla funciona completamente offline. '
                  'Las integraciones son stubs que simulan las respuestas. '
                  'Conectar servicios reales requiere configuración adicional.',
                  style: TextStyle(fontSize: 13, color: Colors.blue[900]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
