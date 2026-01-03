/// Pantalla de configuración de IA Local (GPT4All)
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/settings_provider.dart';
import '../../../app/providers/services_provider.dart';
import '../../../app/theme/app_theme.dart';
import '../../../data/services/local_ai_service.dart';

class LocalAiScreen extends ConsumerStatefulWidget {
  const LocalAiScreen({super.key});

  @override
  ConsumerState<LocalAiScreen> createState() => _LocalAiScreenState();
}

class _LocalAiScreenState extends ConsumerState<LocalAiScreen> {
  final _endpointController = TextEditingController();
  final _promptController = TextEditingController();
  String _selectedModel = 'mistral-7b-instruct';
  bool _isTesting = false;
  bool _isGenerating = false;
  String? _aiResponse;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    final settings = ref.read(settingsNotifierProvider);
    _endpointController.text = settings.localAiEndpoint;
    _selectedModel = settings.localAiModel;
  }

  @override
  void dispose() {
    _endpointController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() => _isTesting = true);
    try {
      final aiService = ref.read(localAiServiceProvider);
      final result = await aiService.testConnection();

      if (mounted) {
        setState(() {
          _aiResponse = result.text;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.success ? 'Conexión probada' : 'Error: ${result.error}',
            ),
            backgroundColor: result.success ? Colors.green : Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isTesting = false);
      }
    }
  }

  Future<void> _sendPrompt() async {
    if (_promptController.text.trim().isEmpty) return;

    setState(() {
      _isGenerating = true;
      _aiResponse = null;
    });

    try {
      final aiService = ref.read(localAiServiceProvider);
      final result = await aiService.chat(_promptController.text);

      if (mounted) {
        setState(() {
          _aiResponse = result.success ? result.text : result.error;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsNotifierProvider);
    final settingsNotifier = ref.read(settingsNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('IA Local'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Toggle principal
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: FamaqColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.psychology,
                      color: FamaqColors.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Habilitar IA Local',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'GPT4All, Ollama, LM Studio',
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: settings.useLocalAi,
                    onChanged: (value) {
                      settingsNotifier.toggleLocalAi(value);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (settings.useLocalAi) ...[
            // Configuración
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Configuración',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Endpoint
                    TextField(
                      controller: _endpointController,
                      decoration: const InputDecoration(
                        labelText: 'Endpoint URL',
                        hintText: 'http://localhost:4891/v1',
                        prefixIcon: Icon(Icons.link),
                      ),
                      onChanged: (value) {
                        settingsNotifier.updateLocalAi(value, _selectedModel);
                      },
                    ),
                    const SizedBox(height: 16),

                    // Modelo
                    DropdownButtonFormField<String>(
                      value: _selectedModel,
                      decoration: const InputDecoration(
                        labelText: 'Modelo',
                        prefixIcon: Icon(Icons.memory),
                      ),
                      items: LocalAiModel.commonModels.map((model) {
                        return DropdownMenuItem(
                          value: model.id,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(model.name),
                              Text(
                                model.description,
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedModel = value);
                          settingsNotifier.updateLocalAi(
                            _endpointController.text,
                            value,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    // Botón probar conexión
                    OutlinedButton.icon(
                      onPressed: _isTesting ? null : _testConnection,
                      icon: _isTesting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.wifi_tethering),
                      label: const Text('Probar Conexión'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Prueba de chat
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Probar Chat',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _promptController,
                      decoration: const InputDecoration(
                        labelText: 'Prompt de prueba',
                        hintText: 'Escribe algo para probar el modelo...',
                        prefixIcon: Icon(Icons.chat_bubble_outline),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _isGenerating ? null : _sendPrompt,
                      icon: _isGenerating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send),
                      label: const Text('Enviar'),
                    ),
                    if (_aiResponse != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.smart_toy,
                                    size: 16, color: Colors.grey[600]),
                                const SizedBox(width: 8),
                                Text(
                                  'Respuesta del modelo',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(_aiResponse!),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Información de uso
            Card(
              color: Colors.green[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.eco, color: Colors.green[700]),
                        const SizedBox(width: 8),
                        Text(
                          'Uso en la App',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[800],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _UsageItem(
                      icon: Icons.description,
                      text: 'Generar cartas de presentación para cotizaciones',
                    ),
                    _UsageItem(
                      icon: Icons.local_offer,
                      text: 'Sugerir textos promocionales personalizados',
                    ),
                    _UsageItem(
                      icon: Icons.support_agent,
                      text: 'Asistente para responder consultas de clientes',
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Nota informativa si está deshabilitado
          if (!settings.useLocalAi) ...[
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.psychology_outlined,
                      size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'IA Local deshabilitada',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Active esta opción para usar modelos de lenguaje '
                    'locales como GPT4All o Ollama.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UsageItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _UsageItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.green[700]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: Colors.green[900]),
            ),
          ),
        ],
      ),
    );
  }
}
