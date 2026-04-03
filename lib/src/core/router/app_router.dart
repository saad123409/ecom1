/// App Router - Navigation and route management
library;

import 'package:flutter/material.dart';

import '../../ui/pages/splash_page.dart';
import '../../ui/pages/home_page.dart';
import '../../ui/pages/product_list_page.dart';
import '../../ui/pages/product_detail_page.dart';
import '../../ui/pages/cart_page.dart';
import '../../ui/pages/checkout_page.dart';
import '../../ui/pages/orders_page.dart';
import '../../ui/pages/order_detail_page.dart';
import '../../ui/pages/profile_page.dart';
import '../../ui/pages/login_page.dart';
import '../../ui/pages/register_page.dart';
import '../../ui/pages/search_page.dart';
import '../../ui/pages/main_navigation_page.dart';
import '../../ui/pages/wishlist_page.dart';
import '../../ui/pages/privacy_policy_page.dart';
import '../../ui/pages/terms_of_service_page.dart';
import '../../ui/pages/account_deletion_page.dart';

/// Centralized route management
class AppRouter {
  AppRouter._();

  // Route names
  static const String splash = '/';
  static const String main = '/main';
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String productList = '/products';
  static const String productDetail = '/product';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orders = '/orders';
  static const String orderDetail = '/order';
  static const String profile = '/profile';
  static const String search = '/search';
  static const String wishlist = '/wishlist';
  static const String privacyPolicy = '/privacy-policy';
  static const String termsOfService = '/terms-of-service';
  static const String accountDeletion = '/account-deletion';

  /// Generate routes based on route settings
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _fadeRoute(const SplashPage(), settings);

      case main:
        return _fadeRoute(const MainNavigationPage(), settings);

      case home:
        return _slideRoute(const HomePage(), settings);

      case login:
        return _slideUpRoute(const LoginPage(), settings);

      case register:
        return _slideUpRoute(const RegisterPage(), settings);

      case productList:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(
          ProductListPage(
            categoryId: args?['categoryId'] as String?,
            categoryName: args?['categoryName'] as String?,
            searchQuery: args?['searchQuery'] as String?,
          ),
          settings,
        );

      case productDetail:
        final productId = settings.arguments as String;
        return _slideRoute(
          ProductDetailPage(productId: productId),
          settings,
        );

      case cart:
        return _slideUpRoute(const CartPage(), settings);

      case checkout:
        return _slideRoute(const CheckoutPage(), settings);

      case orders:
        return _slideRoute(const OrdersPage(), settings);

      case orderDetail:
        final orderId = settings.arguments as String;
        return _slideRoute(
          OrderDetailPage(orderId: orderId),
          settings,
        );

      case profile:
        return _slideRoute(const ProfilePage(), settings);

      case search:
        return _fadeRoute(const SearchPage(), settings);

      case wishlist:
        return _slideRoute(const WishlistPage(), settings);

      case privacyPolicy:
        return _slideRoute(const PrivacyPolicyPage(), settings);

      case termsOfService:
        return _slideRoute(const TermsOfServicePage(), settings);

      case accountDeletion:
        return _slideRoute(const AccountDeletionPage(), settings);

      default:
        return _fadeRoute(
          Scaffold(
            body: Center(
              child: Text('Route not found: ${settings.name}'),
            ),
          ),
          settings,
        );
    }
  }

  /// Slide transition from right
  static PageRouteBuilder<dynamic> _slideRoute(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  /// Slide transition from bottom
  static PageRouteBuilder<dynamic> _slideUpRoute(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;
        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }

  /// Fade transition
  static PageRouteBuilder<dynamic> _fadeRoute(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 250),
    );
  }

  /// Navigate to a route
  static Future<T?> navigateTo<T>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.pushNamed<T>(
      context,
      routeName,
      arguments: arguments,
    );
  }

  /// Navigate and replace current route
  static Future<T?> navigateAndReplace<T>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.pushReplacementNamed<T, dynamic>(
      context,
      routeName,
      arguments: arguments,
    );
  }

  /// Navigate and clear stack
  static Future<T?> navigateAndClearStack<T>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.pushNamedAndRemoveUntil<T>(
      context,
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  /// Go back
  static void goBack(BuildContext context, [dynamic result]) {
    Navigator.pop(context, result);
  }
}
