/// App Constants - Centralized configuration values
library;

import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Shopistr';
  static const String appTagline = 'Handcrafted Wooden Treasures';
  static const String appVersion = '1.0.0';

  // Legal URLs (REQUIRED for Play Store)
  static const String privacyPolicyUrl = 'https://shopistr.com/privacy';
  static const String termsOfServiceUrl = 'https://shopistr.com/terms';

  // Support Contact
  static const String supportEmail = 'support@shopistr.com';
  static const String privacyEmail = 'privacy@shopistr.com';
  static const String websiteUrl = 'https://shopistr.com';

  // API Endpoints (Cloud Functions)
  static String get functionsBaseUrl =>
      'https://us-central1-${dotenv.env['FIREBASE_PROJECT_ID']}.cloudfunctions.net';

  // Razorpay
  static String get razorpayKeyId => dotenv.env['RAZORPAY_KEY_ID'] ?? '';

  // Pagination
  static const int productsPerPage = 20;
  static const int ordersPerPage = 10;

  // Cache durations
  static const Duration productCacheDuration = Duration(minutes: 30);
  static const Duration categoryCacheDuration = Duration(hours: 2);

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration paymentTimeout = Duration(minutes: 5);

  // Image quality
  static const int thumbnailWidth = 300;
  static const int productImageWidth = 800;
  static const int bannerImageWidth = 1200;

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Currency
  static const String currencySymbol = '₹';
  static const String currencyCode = 'INR';

  // Shipping
  static const double freeShippingThreshold = 999.0;
  static const double standardShippingCost = 49.0;
  static const double expressShippingCost = 99.0;
}

/// Firestore collection names
class FirestoreCollections {
  FirestoreCollections._();

  static const String products = 'products';
  static const String categories = 'categories';
  static const String users = 'users';
  static const String carts = 'carts';
  static const String orders = 'orders';
  static const String inventory = 'inventory';
  static const String coupons = 'coupons';
  static const String reviews = 'reviews';
  static const String banners = 'banners';
}

/// Asset paths
class AppAssets {
  AppAssets._();

  // Images
  static const String imagesPath = 'assets/images';
  static const String iconsPath = 'assets/icons';

  // Placeholders
  static const String placeholderProduct = '$imagesPath/placeholder_product.png';
  static const String placeholderUser = '$imagesPath/placeholder_user.png';
  static const String logo = '$imagesPath/logo.png';
  static const String logoLight = '$imagesPath/logo_light.png';

  // Icons
  static const String iconCart = '$iconsPath/cart.svg';
  static const String iconHeart = '$iconsPath/heart.svg';
  static const String iconSearch = '$iconsPath/search.svg';
}

/// Order status enum
enum OrderStatus {
  pending('Pending'),
  confirmed('Confirmed'),
  packed('Packed'),
  shipped('Shipped'),
  outForDelivery('Out for Delivery'),
  delivered('Delivered'),
  cancelled('Cancelled'),
  returned('Returned');

  final String displayName;
  const OrderStatus(this.displayName);

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => OrderStatus.pending,
    );
  }
}

/// Payment status enum
enum PaymentStatus {
  pending('Pending'),
  processing('Processing'),
  completed('Completed'),
  failed('Failed'),
  refunded('Refunded');

  final String displayName;
  const PaymentStatus(this.displayName);

  static PaymentStatus fromString(String value) {
    return PaymentStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => PaymentStatus.pending,
    );
  }
}
