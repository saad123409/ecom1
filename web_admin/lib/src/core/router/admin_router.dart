/// Admin Router - Navigation with route guards
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/products/pages/products_page.dart';
import '../../features/products/pages/product_form_page.dart';
import '../../features/categories/pages/categories_page.dart';
import '../../features/inventory/pages/inventory_page.dart';
import '../../features/orders/pages/orders_page.dart';
import '../../features/orders/pages/order_detail_page.dart';
import '../../features/analytics/pages/analytics_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../widgets/admin_shell.dart';

/// Route names
class AdminRoutes {
  AdminRoutes._();

  static const String login = '/login';
  static const String dashboard = '/';
  static const String categories = '/categories';
  static const String products = '/products';
  static const String productCreate = '/products/create';
  static const String productEdit = '/products/:id/edit';
  static const String inventory = '/inventory';
  static const String orders = '/orders';
  static const String orderDetail = '/orders/:id';
  static const String analytics = '/analytics';
  static const String settings = '/settings';
}

/// Notifier that listens to auth state changes and tells
/// GoRouter to re-evaluate its redirect without recreating the router.
class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen(adminAuthStateProvider, (_, __) => notifyListeners());
    _ref.listen(adminDataProvider, (_, __) => notifyListeners());
  }
  final Ref _ref;
}

/// Single notifier instance – lives as long as the ProviderScope.
final _routerNotifierProvider = Provider<_RouterNotifier>((ref) {
  return _RouterNotifier(ref);
});

/// Stable navigator keys – created once, survive provider rebuilds.
/// Prevents NavigatorState from being disposed while locked during redirects.
final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

/// Router provider – GoRouter is created ONCE and uses refreshListenable
/// to re-evaluate redirects when auth state changes.
final adminRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(_routerNotifierProvider);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AdminRoutes.dashboard,
    debugLogDiagnostics: true,
    refreshListenable: notifier,
    redirect: (context, state) {
      // Read current auth state at redirect time (not watch)
      final authState = ref.read(adminAuthStateProvider);
      final adminData = ref.read(adminDataProvider);

      final isAuthLoading = authState.isLoading;
      final isLoggedIn = authState.valueOrNull != null;
      final isLoginRoute = state.matchedLocation == AdminRoutes.login;
      final isAdminDataLoading = adminData.isLoading;
      final isAdmin = adminData.valueOrNull?.isAdmin ?? false;

      // Auth still loading – don't redirect, wait for Firebase to resolve
      if (isAuthLoading) {
        return null;
      }

      // Not logged in – redirect to login, preserving the intended URL
      if (!isLoggedIn && !isLoginRoute) {
        final intended = state.matchedLocation;
        if (intended != AdminRoutes.dashboard) {
          return '${AdminRoutes.login}?redirect=${Uri.encodeComponent(intended)}';
        }
        return AdminRoutes.login;
      }

      // Logged in but admin data still loading – stay on current page
      if (isLoggedIn && isAdminDataLoading && !isLoginRoute) {
        return null;
      }

      // Logged in but not admin – redirect to login with error
      if (isLoggedIn && !isAdmin && !isAdminDataLoading && !isLoginRoute) {
        return '${AdminRoutes.login}?error=not_admin';
      }

      // Logged in as admin sitting on login page – go to intended or dashboard
      if (isLoggedIn && isAdmin && isLoginRoute) {
        final redirect = state.uri.queryParameters['redirect'];
        if (redirect != null && redirect.isNotEmpty) {
          return Uri.decodeComponent(redirect);
        }
        return AdminRoutes.dashboard;
      }

      return null;
    },
    routes: [
      // Login route (no shell)
      GoRoute(
        path: AdminRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),

      // Admin shell with sidebar navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: AdminRoutes.dashboard,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardPage(),
            ),
          ),
          GoRoute(
            path: AdminRoutes.categories,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: CategoriesPage(),
            ),
          ),
          GoRoute(
            path: AdminRoutes.products,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProductsPage(),
            ),
          ),
          GoRoute(
            path: AdminRoutes.productCreate,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProductFormPage(),
            ),
          ),
          GoRoute(
            path: AdminRoutes.productEdit,
            pageBuilder: (context, state) {
              final productId = state.pathParameters['id']!;
              return NoTransitionPage(
                child: ProductFormPage(productId: productId),
              );
            },
          ),
          GoRoute(
            path: AdminRoutes.inventory,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: InventoryPage(),
            ),
          ),
          GoRoute(
            path: AdminRoutes.orders,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: OrdersPage(),
            ),
          ),
          GoRoute(
            path: AdminRoutes.orderDetail,
            pageBuilder: (context, state) {
              final orderId = state.pathParameters['id']!;
              return NoTransitionPage(
                child: OrderDetailPage(orderId: orderId),
              );
            },
          ),
          GoRoute(
            path: AdminRoutes.analytics,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AnalyticsPage(),
            ),
          ),
          GoRoute(
            path: AdminRoutes.settings,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsPage(),
            ),
          ),
        ],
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
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.matchedLocation,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AdminRoutes.dashboard),
              child: const Text('Go to Dashboard'),
            ),
          ],
        ),
      ),
    ),
  );

  // Dispose the router when the provider is torn down (e.g. hot restart).
  // This prevents the "!_debugLocked is not true" assertion during Navigator dispose.
  ref.onDispose(() => router.dispose());

  return router;
});
