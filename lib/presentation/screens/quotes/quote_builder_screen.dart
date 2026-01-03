/// Pantalla de creación/edición de cotizaciones
/// Quote Builder: seleccionar cliente, agregar items, calcular totales
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers/repositories_provider.dart';
import '../../../app/theme/app_theme.dart';
import '../../../domain/entities/client.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/entities/quote.dart';

class QuoteBuilderScreen extends ConsumerStatefulWidget {
  final String? quoteId;
  final String? clientId;

  const QuoteBuilderScreen({super.key, this.quoteId, this.clientId});

  @override
  ConsumerState<QuoteBuilderScreen> createState() => _QuoteBuilderScreenState();
}

class _QuoteBuilderScreenState extends ConsumerState<QuoteBuilderScreen> {
  Client? _selectedClient;
  final List<_QuoteItemDraft> _items = [];
  final _notesController = TextEditingController();
  double _taxRate = 16.0;
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.quoteId != null;
    if (widget.clientId != null) {
      _loadClient(widget.clientId!);
    }
    if (_isEditing) {
      _loadQuote();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadClient(String clientId) async {
    final repo = ref.read(clientRepositoryProvider);
    final client = await repo.getById(clientId);
    if (mounted && client != null) {
      setState(() => _selectedClient = client);
    }
  }

  Future<void> _loadQuote() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(quoteRepositoryProvider);
      final quote = await repo.getById(widget.quoteId!);
      if (quote != null && mounted) {
        setState(() {
          _selectedClient = quote.client;
          _notesController.text = quote.notes ?? '';
          _taxRate = quote.taxRate;
          _items.clear();
          for (final item in quote.items) {
            _items.add(_QuoteItemDraft(
              product: item.product,
              quantity: item.quantity,
              unitPrice: item.unitPrice,
              discountPercent: item.discountPercent,
            ));
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  double get _subtotal =>
      _items.fold(0, (sum, item) => sum + item.totalWithDiscount);
  double get _taxAmount => _subtotal * (_taxRate / 100);
  double get _total => _subtotal + _taxAmount;

  Future<void> _selectClient() async {
    final clients = await ref.read(clientRepositoryProvider).getAll();

    if (!mounted) return;

    final selected = await showModalBottomSheet<Client>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Seleccionar Cliente',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: clients.length,
                itemBuilder: (context, index) {
                  final client = clients[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: FamaqColors.primary.withValues(alpha: 0.1),
                      child: Text(
                        client.name[0].toUpperCase(),
                        style: const TextStyle(color: FamaqColors.primary),
                      ),
                    ),
                    title: Text(client.name),
                    subtitle: Text(client.company ?? client.email),
                    onTap: () => Navigator.pop(context, client),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      setState(() => _selectedClient = selected);
    }
  }

  Future<void> _addProduct() async {
    final products = await ref.read(productRepositoryProvider).getAll();

    if (!mounted) return;

    final selected = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Agregar Producto',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey[200],
                      child: const Icon(Icons.agriculture, color: Colors.grey),
                    ),
                    title: Text(product.name),
                    subtitle: Text(product.sku),
                    trailing: Text(
                      '\$${product.basePrice.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () => Navigator.pop(context, product),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      setState(() {
        _items.add(_QuoteItemDraft(
          product: selected,
          quantity: 1,
          unitPrice: selected.basePrice,
        ));
      });
    }
  }

  void _editItem(int index) {
    final item = _items[index];
    final quantityController =
        TextEditingController(text: item.quantity.toString());
    final priceController =
        TextEditingController(text: item.unitPrice.toStringAsFixed(2));
    final discountController =
        TextEditingController(text: item.discountPercent.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.product.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(labelText: 'Cantidad'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Precio unitario'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: discountController,
              decoration: const InputDecoration(labelText: 'Descuento (%)'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _items.removeAt(index));
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                _items[index] = _QuoteItemDraft(
                  product: item.product,
                  quantity: int.tryParse(quantityController.text) ?? 1,
                  unitPrice:
                      double.tryParse(priceController.text) ?? item.unitPrice,
                  discountPercent:
                      double.tryParse(discountController.text) ?? 0,
                );
              });
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveQuote() async {
    if (_selectedClient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione un cliente')),
      );
      return;
    }

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agregue al menos un producto')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(quoteRepositoryProvider);

      final quoteItems = _items
          .map((item) => QuoteItem(
                id: 'item-${DateTime.now().millisecondsSinceEpoch}-${_items.indexOf(item)}',
                product: item.product,
                quantity: item.quantity,
                unitPrice: item.unitPrice,
                discountPercent: item.discountPercent,
              ))
          .toList();

      final quote = Quote(
        id: widget.quoteId ?? '',
        folio: '', // Se genera en el repositorio
        client: _selectedClient!,
        items: quoteItems,
        taxRate: _taxRate,
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      Quote savedQuote;
      if (_isEditing) {
        savedQuote = await repo.update(quote);
      } else {
        savedQuote = await repo.create(quote);
      }

      // Invalidar el provider para que se actualice en home
      ref.invalidate(recentQuotesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Cotización actualizada'
                  : 'Cotización ${savedQuote.folio} creada',
            ),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Cotización' : 'Nueva Cotización'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveQuote,
            child: _isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Guardar'),
          ),
        ],
      ),
      body: _isLoading && _isEditing && _items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cliente
                  Text(
                    'Cliente',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _selectedClient != null
                            ? FamaqColors.primary.withValues(alpha: 0.1)
                            : Colors.grey[200],
                        child: _selectedClient != null
                            ? Text(
                                _selectedClient!.name[0].toUpperCase(),
                                style:
                                    const TextStyle(color: FamaqColors.primary),
                              )
                            : const Icon(Icons.person_add, color: Colors.grey),
                      ),
                      title: Text(
                        _selectedClient?.name ?? 'Seleccionar cliente',
                        style: TextStyle(
                          color: _selectedClient != null
                              ? null
                              : Colors.grey[600],
                        ),
                      ),
                      subtitle: _selectedClient != null
                          ? Text(_selectedClient!.company ?? _selectedClient!.email)
                          : null,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _selectClient,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Productos
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Productos',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      TextButton.icon(
                        onPressed: _addProduct,
                        icon: const Icon(Icons.add),
                        label: const Text('Agregar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_items.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.inventory_2_outlined,
                                  size: 48, color: Colors.grey[400]),
                              const SizedBox(height: 8),
                              Text(
                                'No hay productos agregados',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    ...List.generate(_items.length, (index) {
                      final item = _items[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(
                            item.product.name,
                            style: const TextStyle(fontSize: 14),
                          ),
                          subtitle: Text(
                            '${item.quantity} x \$${item.unitPrice.toStringAsFixed(2)}'
                            '${item.discountPercent > 0 ? ' (-${item.discountPercent.toStringAsFixed(0)}%)' : ''}',
                          ),
                          trailing: Text(
                            '\$${item.totalWithDiscount.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onTap: () => _editItem(index),
                        ),
                      );
                    }),
                  const SizedBox(height: 24),

                  // Notas
                  Text(
                    'Notas (opcional)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Notas adicionales para la cotización...',
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Resumen
                  Card(
                    color: FamaqColors.primary.withValues(alpha: 0.05),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _SummaryRow(
                              label: 'Subtotal',
                              value: '\$${_subtotal.toStringAsFixed(2)}'),
                          const SizedBox(height: 8),
                          _SummaryRow(
                              label: 'IVA (${_taxRate.toStringAsFixed(0)}%)',
                              value: '\$${_taxAmount.toStringAsFixed(2)}'),
                          const Divider(),
                          _SummaryRow(
                            label: 'Total',
                            value: '\$${_total.toStringAsFixed(2)} MXN',
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
    );
  }
}

class _QuoteItemDraft {
  final Product product;
  final int quantity;
  final double unitPrice;
  final double discountPercent;

  _QuoteItemDraft({
    required this.product,
    required this.quantity,
    required this.unitPrice,
    this.discountPercent = 0,
  });

  double get subtotal => unitPrice * quantity;
  double get totalWithDiscount => subtotal * (1 - discountPercent / 100);
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: isBold ? 16 : 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: isBold ? 18 : 14,
            color: isBold ? FamaqColors.primary : null,
          ),
        ),
      ],
    );
  }
}
