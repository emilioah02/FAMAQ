/// Pantalla de vista previa de cotización (tipo PDF)
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers/repositories_provider.dart';
import '../../../app/providers/services_provider.dart';
import '../../../app/providers/settings_provider.dart';
import '../../../app/theme/app_theme.dart';
import '../../../domain/entities/quote.dart';

class QuotePreviewScreen extends ConsumerStatefulWidget {
  final String quoteId;

  const QuotePreviewScreen({super.key, required this.quoteId});

  @override
  ConsumerState<QuotePreviewScreen> createState() => _QuotePreviewScreenState();
}

class _QuotePreviewScreenState extends ConsumerState<QuotePreviewScreen> {
  Quote? _quote;
  bool _isLoading = true;
  bool _isExporting = false;
  Uint8List? _logoBytes;

  @override
  void initState() {
    super.initState();
    _loadQuote();
    _loadLogo();
  }

  Future<void> _loadLogo() async {
    try {
      final data = await rootBundle.load('assets/logo.png');
      _logoBytes = data.buffer.asUint8List();
    } catch (_) {
      // Logo no disponible, se usará placeholder
    }
  }

  Future<void> _loadQuote() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(quoteRepositoryProvider);
      _quote = await repo.getById(widget.quoteId);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _changeStatus(QuoteStatus newStatus) async {
    if (_quote == null) return;

    final repo = ref.read(quoteRepositoryProvider);
    await repo.updateStatus(widget.quoteId, newStatus);
    _loadQuote();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Estado actualizado a: ${newStatus.displayName}'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _exportPdf() async {
    if (_quote == null || _isExporting) return;

    setState(() => _isExporting = true);

    try {
      final pdfService = ref.read(pdfServiceProvider);
      final settings = ref.read(settingsNotifierProvider);

      await pdfService.shareQuote(
        quote: _quote!,
        settings: settings,
        logoBytes: _logoBytes,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsNotifierProvider);

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cotización')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_quote == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              const Text('Cotización no encontrada'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Volver'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_quote!.folio),
        actions: [
          PopupMenuButton<QuoteStatus>(
            icon: const Icon(Icons.more_vert),
            onSelected: _changeStatus,
            itemBuilder: (context) => QuoteStatus.values
                .where((s) => s != _quote!.status)
                .map((status) => PopupMenuItem(
                      value: status,
                      child: Row(
                        children: [
                          Icon(
                            _getStatusIcon(status),
                            color: _getStatusColor(status),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text('Marcar como ${status.displayName}'),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.companyName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Implementos Agrícolas',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            settings.companyPhone,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[500]),
                          ),
                          Text(
                            settings.companyEmail,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                // Info cotización
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'COTIZACIÓN',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: FamaqColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _quote!.folio,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStatusColor(_quote!.status).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _quote!.status.displayName,
                        style: TextStyle(
                          color: _getStatusColor(_quote!.status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Cliente
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CLIENTE',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _quote!.client.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_quote!.client.company != null)
                        Text(_quote!.client.company!),
                      Text(_quote!.client.email),
                      Text(_quote!.client.phone),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Fechas
                Row(
                  children: [
                    Expanded(
                      child: _InfoBox(
                        label: 'Fecha',
                        value: _formatDate(_quote!.createdAt),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _InfoBox(
                        label: 'Válido hasta',
                        value: _formatDate(_quote!.expiresAt),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Tabla de items
                const Text(
                  'DETALLE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Table(
                  columnWidths: const {
                    0: FlexColumnWidth(3),
                    1: FlexColumnWidth(1),
                    2: FlexColumnWidth(1.5),
                    3: FlexColumnWidth(1.5),
                  },
                  border: TableBorder.all(color: Colors.grey.shade300),
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.grey[100]),
                      children: const [
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('Producto',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('Cant.',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('P. Unit.',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('Subtotal',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    ..._quote!.items.map((item) => TableRow(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name),
                                  Text(
                                    item.product.sku,
                                    style: TextStyle(
                                        fontSize: 11, color: Colors.grey[500]),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(item.quantity.toString()),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                  '\$${item.unitPrice.toStringAsFixed(2)}'),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child:
                                  Text('\$${item.total.toStringAsFixed(2)}'),
                            ),
                          ],
                        )),
                  ],
                ),
                const SizedBox(height: 16),

                // Totales
                Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    width: 250,
                    child: Column(
                      children: [
                        _TotalRow(
                            label: 'Subtotal',
                            value: '\$${_quote!.subtotal.toStringAsFixed(2)}'),
                        _TotalRow(
                          label: 'IVA (${_quote!.taxRate.toStringAsFixed(0)}%)',
                          value: '\$${_quote!.taxAmount.toStringAsFixed(2)}',
                        ),
                        const Divider(),
                        _TotalRow(
                          label: 'TOTAL',
                          value: '\$${_quote!.total.toStringAsFixed(2)} MXN',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Notas
                if (_quote!.notes != null && _quote!.notes!.isNotEmpty) ...[
                  const Text(
                    'NOTAS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(_quote!.notes!),
                  const SizedBox(height: 24),
                ],

                // Términos
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Términos y Condiciones',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '• Vigencia: ${_quote!.validityDays} días\n'
                        '• Precios sujetos a cambio sin previo aviso\n'
                        '• Garantía de 1 año por defectos de fabricación\n'
                        '• Tiempo de entrega: consultar disponibilidad',
                        style:
                            TextStyle(fontSize: 11, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isExporting ? null : _exportPdf,
                  icon: _isExporting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.picture_as_pdf),
                  label: Text(_isExporting ? 'Exportando...' : 'Exportar PDF'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Enviar por email no implementado en plantilla'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('Enviar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Color _getStatusColor(QuoteStatus status) {
    switch (status) {
      case QuoteStatus.draft:
        return Colors.grey;
      case QuoteStatus.sent:
        return Colors.blue;
      case QuoteStatus.accepted:
        return Colors.green;
      case QuoteStatus.rejected:
        return Colors.red;
      case QuoteStatus.expired:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(QuoteStatus status) {
    switch (status) {
      case QuoteStatus.draft:
        return Icons.edit;
      case QuoteStatus.sent:
        return Icons.send;
      case QuoteStatus.accepted:
        return Icons.check_circle;
      case QuoteStatus.rejected:
        return Icons.cancel;
      case QuoteStatus.expired:
        return Icons.timer_off;
    }
  }
}

class _InfoBox extends StatelessWidget {
  final String label;
  final String value;

  const _InfoBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _TotalRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
              color: isBold ? FamaqColors.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}
