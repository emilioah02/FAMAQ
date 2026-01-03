/// Router de la aplicación FAMAQ usando go_router
/// Define todas las rutas y navegación
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/clients/clients_list_screen.dart';
import '../../presentation/screens/clients/client_detail_screen.dart';
import '../../presentation/screens/clients/client_form_screen.dart';
import '../../presentation/screens/products/products_screen.dart';
import '../../presentation/screens/products/product_detail_screen.dart';
import '../../presentation/screens/quotes/quotes_list_screen.dart';
import '../../presentation/screens/quotes/quote_builder_screen.dart';
import '../../presentation/screens/quotes/quote_preview_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/settings/integrations_screen.dart';
import '../../presentation/screens/settings/local_ai_screen.dart';
import '../providers/auth_provider.dart';

/// Rutas nombradas de la aplicación
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';

  // Clientes
  static const String clients = '/clients';
  static const String clientDetail = '/clients/:id';
  static const String clientNew = '/clients/new';
  static const String clientEdit = '/clients/:id/edit';

  // Productos
  static const String products = '/products';
  static const String productDetail = '/products/:id';

  // Cotizaciones
  static const String quotes = '/quotes';
  static const String quoteNew = '/quotes/new';
  static const String quoteEdit = '/quotes/:id/edit';
  static const String quotePreview = '/quotes/:id/preview';

  // Configuración
  static const String settings = '/settings';
  static const String integrations = '/settings/integrations';
  static const String localAi = '/settings/ai';
}

/// Provider del router
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isLoggingIn = state.matchedLocation == AppRoutes.login;
      final isSplash = state.matchedLocation == AppRoutes.splash;

      // Si está en splash, dejar que maneje su propia lógica
      if (isSplash) return null;

      // Si no está logueado y no está en login, redirigir a login
      if (!isLoggedIn && !isLoggingIn) {
        return AppRoutes.login;
      }

      // Si está logueado y está en login, redirigir a home
      if (isLoggedIn && isLoggingIn) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      // Splash
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // Login
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),

      // Home/Dashboard
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),

      // Clientes
      GoRoute(
        path: AppRoutes.clients,
        builder: (context, state) => const ClientsListScreen(),
      ),
      GoRoute(
        path: AppRoutes.clientNew,
        builder: (context, state) => const ClientFormScreen(),
      ),
      GoRoute(
        path: '/clients/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ClientDetailScreen(clientId: id);
        },
        routes: [
          GoRoute(
            path: 'edit',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return ClientFormScreen(clientId: id);
            },
          ),
        ],
      ),

      // Productos
      GoRoute(
        path: AppRoutes.products,
        builder: (context, state) {
          final category = state.uri.queryParameters['category'];
          return ProductsScreen(initialCategory: category);
        },
      ),
      GoRoute(
        path: '/products/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ProductDetailScreen(productId: id);
        },
      ),

      // Cotizaciones
      GoRoute(
        path: AppRoutes.quotes,
        builder: (context, state) => const QuotesListScreen(),
      ),
      GoRoute(
        path: AppRoutes.quoteNew,
        builder: (context, state) {
          final clientId = state.uri.queryParameters['clientId'];
          return QuoteBuilderScreen(clientId: clientId);
        },
      ),
      GoRoute(
        path: '/quotes/:id/edit',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return QuoteBuilderScreen(quoteId: id);
        },
      ),
      GoRoute(
        path: '/quotes/:id/preview',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return QuotePreviewScreen(quoteId: id);
        },
      ),

      // Configuración
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.integrations,
        builder: (context, state) => const IntegrationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.localAi,
        builder: (context, state) => const LocalAiScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Página no encontrada',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(state.matchedLocation),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Ir al inicio'),
            ),
          ],
        ),
      ),
    ),
  );
});
