/// App Constants for Admin Panel
library;

/// Firestore collection names
class FirestoreCollections {
  FirestoreCollections._();

  static const String users = 'users';
  static const String products = 'products';
  static const String categories = 'categories';
  static const String orders = 'orders';
  static const String inventory = 'inventory';
  static const String inventoryLogs = 'inventory_logs';
  static const String coupons = 'coupons';
  static const String banners = 'banners';
  static const String analytics = 'analytics';
  static const String settings = 'settings';
}

/// Alias for backwards compatibility
class AppConstants {
  AppConstants._();
  
  // Collections
  static const String productsCollection = 'products';
  static const String categoriesCollection = 'categories';
  static const String ordersCollection = 'orders';
  static const String inventoryLogsCollection = 'inventory_logs';
  
  // Storage paths
  static const String productImagesPath = 'products/images';
  static const String productVideosPath = 'products/videos';
  
  // Thresholds
  static const int lowStockThreshold = 10;
  
  // File size limits (in bytes)
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxVideoSize = 100 * 1024 * 1024; // 100MB
}

/// Storage paths
class StoragePaths {
  StoragePaths._();

  static const String productImages = 'products/images';
  static const String productVideos = 'products/videos';
  static const String categoryImages = 'categories';
  static const String bannerImages = 'banners';
}

/// Admin configuration
class AdminConfig {
  AdminConfig._();

  /// Default low stock threshold
  static const int defaultLowStockThreshold = 10;

  /// Maximum file sizes
  static const int maxImageSizeMB = 5;
  static const int maxVideoSizeMB = 100;

  /// Allowed file types
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];
  static const List<String> allowedVideoTypes = ['mp4', 'webm', 'mov'];

  /// Pagination
  static const int defaultPageSize = 25;
  static const List<int> pageSizeOptions = [10, 25, 50, 100];

  /// Order statuses
  static const List<String> orderStatuses = [
    'pending',
    'confirmed',
    'processing',
    'packed',
    'shipped',
    'out_for_delivery',
    'delivered',
    'cancelled',
    'returned',
    'refunded',
  ];

  /// Payment statuses
  static const List<String> paymentStatuses = [
    'pending',
    'completed',
    'failed',
    'refunded',
  ];
}

/// Order status display names and colors
class OrderStatusConfig {
  static const Map<String, String> displayNames = {
    'pending': 'Pending',
    'confirmed': 'Confirmed',
    'processing': 'Processing',
    'packed': 'Packed',
    'shipped': 'Shipped',
    'out_for_delivery': 'Out for Delivery',
    'delivered': 'Delivered',
    'cancelled': 'Cancelled',
    'returned': 'Returned',
    'refunded': 'Refunded',
  };

  static const Map<String, int> colorValues = {
    'pending': 0xFFFFA726,       // Orange
    'confirmed': 0xFF42A5F5,     // Blue
    'processing': 0xFF7E57C2,    // Purple
    'packed': 0xFF26A69A,        // Teal
    'shipped': 0xFF5C6BC0,       // Indigo
    'out_for_delivery': 0xFF66BB6A, // Green
    'delivered': 0xFF43A047,     // Dark Green
    'cancelled': 0xFFEF5350,     // Red
    'returned': 0xFFFF7043,      // Deep Orange
    'refunded': 0xFF78909C,      // Blue Grey
  };
}
