/// Pantalla principal / Dashboard
/// Muestra resumen, accesos rápidos y navegación principal
library;

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers/auth_provider.dart';
import '../../../app/providers/repositories_provider.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../domain/entities/product.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isDemoMode = ref.watch(isDemoModeProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              FamaqColors.primary.withValues(alpha: 0.08),
              FamaqColors.background,
              FamaqColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              // Refrescar datos
            },
            child: CustomScrollView(
              slivers: [
                // AppBar con glass
                SliverAppBar(
                  floating: true,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  title: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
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
                      const SizedBox(width: 10),
                      const Text(
                        'FAMAQ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    if (isDemoMode)
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: FamaqColors.secondary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: FamaqColors.secondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Text(
                          'DEMO',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: FamaqColors.secondary,
                          ),
                        ),
                      ),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: FamaqColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.settings_outlined, size: 20),
                      ),
                      onPressed: () => context.push(AppRoutes.settings),
                    ),
                  ],
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Header con saludo
                      _buildHeaderCard(context, user?.displayName ?? 'Usuario'),
                      const SizedBox(height: 20),

                      // Acciones rápidas
                      _buildQuickActions(context),
                      const SizedBox(height: 24),

                      // Categorías de productos
                      Text(
                        'Catálogo por Categoría',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: FamaqColors.primary,
                            ),
                      ),
                      const SizedBox(height: 12),
                      _buildCategoryGrid(context, ref),
                      const SizedBox(height: 24),

                      // Clientes recientes
                      _buildRecentClientsSection(context, ref),
                      const SizedBox(height: 24),

                      // Cotizaciones recientes
                      _buildRecentQuotesSection(context, ref),
                      const SizedBox(height: 80), // Espacio para el FAB
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildGlassNavBar(context),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: FamaqColors.secondary.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () => context.push(AppRoutes.quoteNew),
          icon: const Icon(Icons.add),
          label: const Text('Nueva Cotización'),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, String userName) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            FamaqColors.primary,
            FamaqColors.primary.withValues(alpha: 0.85),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: FamaqColors.primary.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Hola, $userName!',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Sistema de Cotizaciones',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.agriculture,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            icon: Icons.person_add_outlined,
            label: 'Nuevo Cliente',
            color: FamaqColors.primary,
            onTap: () => context.push(AppRoutes.clientNew),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.description_outlined,
            label: 'Nueva Cotización',
            color: FamaqColors.secondary,
            onTap: () => context.push(AppRoutes.quoteNew),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryGrid(BuildContext context, WidgetRef ref) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: ProductCategory.values.map((category) {
        return _CategoryCard(
          category: category,
          onTap: () => context.push('${AppRoutes.products}?category=${category.name}'),
        );
      }).toList(),
    );
  }

  Widget _buildRecentClientsSection(BuildContext context, WidgetRef ref) {
    final clientsAsync = ref.watch(recentClientsProvider(3));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Clientes Recientes',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: FamaqColors.primary,
                  ),
            ),
            TextButton(
              onPressed: () => context.push(AppRoutes.clients),
              child: const Text('Ver todos'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        clientsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => _buildEmptyState(
            context,
            icon: Icons.error_outline,
            message: 'Error al cargar clientes',
          ),
          data: (clients) => clients.isNotEmpty
              ? Column(
                  children: clients.map((client) => _buildGlassListTile(
                        context,
                        leading: CircleAvatar(
                          backgroundColor: FamaqColors.primary.withValues(alpha: 0.15),
                          child: Text(
                            client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
                            style: const TextStyle(
                              color: FamaqColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: client.name,
                        subtitle: client.company ?? client.email,
                        onTap: () => context.push('/clients/${client.id}'),
                      )).toList(),
                )
              : _buildEmptyState(
                  context,
                  icon: Icons.people_outline,
                  message: 'No hay clientes registrados',
                ),
        ),
      ],
    );
  }

  Widget _buildRecentQuotesSection(BuildContext context, WidgetRef ref) {
    final quotesAsync = ref.watch(recentQuotesProvider(3));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Cotizaciones Recientes',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: FamaqColors.primary,
                  ),
            ),
            TextButton(
              onPressed: () => context.push(AppRoutes.quotes),
              child: const Text('Ver todas'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        quotesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => _buildEmptyState(
            context,
            icon: Icons.error_outline,
            message: 'Error al cargar cotizaciones',
          ),
          data: (quotes) => quotes.isNotEmpty
              ? Column(
                  children: quotes.map((quote) => _buildGlassListTile(
                        context,
                        leading: CircleAvatar(
                          backgroundColor: _getStatusColor(quote.status).withValues(alpha: 0.15),
                          child: Icon(
                            Icons.description,
                            color: _getStatusColor(quote.status),
                            size: 20,
                          ),
                        ),
                        title: quote.folio,
                        subtitle: quote.client.name,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '\$${quote.total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: FamaqColors.primary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _getStatusColor(quote.status).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                quote.status.displayName,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: _getStatusColor(quote.status),
                                ),
                              ),
                            ),
                          ],
                        ),
                        onTap: () => context.push('/quotes/${quote.id}/preview'),
                      )).toList(),
                )
              : _buildEmptyState(
                  context,
                  icon: Icons.description_outlined,
                  message: 'No hay cotizaciones',
                  action: ElevatedButton.icon(
                    onPressed: () => context.push(AppRoutes.quoteNew),
                    icon: const Icon(Icons.add),
                    label: const Text('Crear primera'),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildGlassListTile(
    BuildContext context, {
    required Widget leading,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: leading,
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
        trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required IconData icon,
    required String message,
    Widget? action,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            if (action != null) ...[
              const SizedBox(height: 12),
              action,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGlassNavBar(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            border: Border(
              top: BorderSide(color: Colors.grey.shade200),
            ),
          ),
          child: NavigationBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedIndex: 0,
            onDestinationSelected: (index) {
              switch (index) {
                case 0:
                  break;
                case 1:
                  context.push(AppRoutes.clients);
                  break;
                case 2:
                  context.push(AppRoutes.products);
                  break;
                case 3:
                  context.push(AppRoutes.quotes);
                  break;
              }
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Inicio',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: 'Clientes',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: 'Productos',
              ),
              NavigationDestination(
                icon: Icon(Icons.request_quote_outlined),
                selectedIcon: Icon(Icons.request_quote),
                label: 'Cotizaciones',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(dynamic status) {
    switch (status.name) {
      case 'draft':
        return Colors.grey;
      case 'sent':
        return FamaqColors.info;
      case 'accepted':
        return FamaqColors.success;
      case 'rejected':
        return FamaqColors.error;
      case 'expired':
        return FamaqColors.warning;
      default:
        return Colors.grey;
    }
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final ProductCategory category;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.onTap,
  });

  Color get _categoryColor {
    switch (category) {
      case ProductCategory.preparacionTerreno:
        return FamaqColors.categoryPreparacion;
      case ProductCategory.siembra:
        return FamaqColors.categorySiembra;
      case ProductCategory.fertilizacionAspersion:
        return FamaqColors.categoryFertilizacion;
      case ProductCategory.cosecha:
        return FamaqColors.categoryCosecha;
      case ProductCategory.postcosecha:
        return FamaqColors.categoryPostcosecha;
    }
  }

  IconData get _categoryIcon {
    switch (category) {
      case ProductCategory.preparacionTerreno:
        return Icons.landscape;
      case ProductCategory.siembra:
        return Icons.grass;
      case ProductCategory.fertilizacionAspersion:
        return Icons.water_drop;
      case ProductCategory.cosecha:
        return Icons.agriculture;
      case ProductCategory.postcosecha:
        return Icons.warehouse;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            _categoryColor.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _categoryColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: _categoryColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _categoryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_categoryIcon, color: _categoryColor, size: 22),
                ),
                const SizedBox(height: 10),
                Text(
                  category.displayName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.grey.shade800,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
