/// Dashboard Providers - KPIs and data fetching
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/constants.dart';

/// Dashboard KPIs data class
class DashboardKPIs {
  final double totalRevenue;
  final int totalOrders;
  final int activeProducts;
  final int totalCategories;
  final int lowStockCount;
  final double? revenueTrend;
  final double? ordersTrend;

  const DashboardKPIs({
    required this.totalRevenue,
    required this.totalOrders,
    required this.activeProducts,
    required this.totalCategories,
    required this.lowStockCount,
    this.revenueTrend,
    this.ordersTrend,
  });
}

/// Low stock product
class LowStockProduct {
  final String id;
  final String title;
  final String? imageUrl;
  final int stock;
  final int threshold;

  const LowStockProduct({
    required this.id,
    required this.title,
    this.imageUrl,
    required this.stock,
    required this.threshold,
  });
}

/// Recent order for dashboard
class RecentOrder {
  final String id;
  final String customerName;
  final String? customerEmail;
  final double total;
  final String status;
  final String paymentStatus;
  final DateTime createdAt;
  final int itemCount;

  const RecentOrder({
    required this.id,
    required this.customerName,
    this.customerEmail,
    required this.total,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
    required this.itemCount,
  });
}

/// Dashboard KPIs provider
final dashboardKPIsProvider = FutureProvider<DashboardKPIs>((ref) async {
  final firestore = FirebaseFirestore.instance;
  final now = DateTime.now();
  final thirtyDaysAgo = now.subtract(const Duration(days: 30));
  final sixtyDaysAgo = now.subtract(const Duration(days: 60));

  // Get orders from last 30 days
  final ordersSnapshot = await firestore
      .collection(FirestoreCollections.orders)
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(thirtyDaysAgo))
      .get();

  // Calculate revenue and order count
  double totalRevenue = 0;
  for (final doc in ordersSnapshot.docs) {
    final data = doc.data();
    if (data['paymentStatus'] == 'completed') {
      totalRevenue += (data['total'] as num?)?.toDouble() ?? 0;
    }
  }
  final totalOrders = ordersSnapshot.docs.length;

  // Get previous 30 days for trend calculation
  final prevOrdersSnapshot = await firestore
      .collection(FirestoreCollections.orders)
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(sixtyDaysAgo))
      .where('createdAt', isLessThan: Timestamp.fromDate(thirtyDaysAgo))
      .get();

  double prevRevenue = 0;
  for (final doc in prevOrdersSnapshot.docs) {
    final data = doc.data();
    if (data['paymentStatus'] == 'completed') {
      prevRevenue += (data['total'] as num?)?.toDouble() ?? 0;
    }
  }
  final prevOrders = prevOrdersSnapshot.docs.length;

  // Calculate trends
  final revenueTrend = prevRevenue > 0
      ? ((totalRevenue - prevRevenue) / prevRevenue * 100)
      : null;
  final ordersTrend = prevOrders > 0
      ? ((totalOrders - prevOrders) / prevOrders * 100)
      : null;

  // Get active products count
  final productsSnapshot = await firestore
      .collection(FirestoreCollections.products)
      .where('isActive', isEqualTo: true)
      .count()
      .get();
  final activeProducts = productsSnapshot.count ?? 0;

  // Get categories count
  final categoriesSnapshot = await firestore
      .collection(FirestoreCollections.categories)
      .where('isActive', isEqualTo: true)
      .count()
      .get();
  final totalCategories = categoriesSnapshot.count ?? 0;

  // Get low stock count
  final lowStockSnapshot = await firestore
      .collection(FirestoreCollections.products)
      .where('isActive', isEqualTo: true)
      .where('stock', isLessThanOrEqualTo: AdminConfig.defaultLowStockThreshold)
      .count()
      .get();
  final lowStockCount = lowStockSnapshot.count ?? 0;

  return DashboardKPIs(
    totalRevenue: totalRevenue,
    totalOrders: totalOrders,
    activeProducts: activeProducts,
    totalCategories: totalCategories,
    lowStockCount: lowStockCount,
    revenueTrend: revenueTrend,
    ordersTrend: ordersTrend,
  );
});

/// Recent orders provider (last 10)
final recentOrdersProvider = FutureProvider<List<RecentOrder>>((ref) async {
  final firestore = FirebaseFirestore.instance;

  final snapshot = await firestore
      .collection(FirestoreCollections.orders)
      .orderBy('createdAt', descending: true)
      .limit(10)
      .get();

  return snapshot.docs.map((doc) {
    final data = doc.data();
    final shippingAddress = data['shippingAddress'] as Map<String, dynamic>?;
    final items = data['items'] as List? ?? [];

    return RecentOrder(
      id: doc.id,
      customerName: shippingAddress?['name'] as String? ?? 'Unknown',
      customerEmail: data['customerEmail'] as String?,
      total: (data['total'] as num?)?.toDouble() ?? 0,
      status: data['status'] as String? ?? 'pending',
      paymentStatus: data['paymentStatus'] as String? ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      itemCount: items.length,
    );
  }).toList();
});

/// Low stock products provider
final lowStockProductsProvider = FutureProvider<List<LowStockProduct>>((ref) async {
  final firestore = FirebaseFirestore.instance;

  final snapshot = await firestore
      .collection(FirestoreCollections.products)
      .where('isActive', isEqualTo: true)
      .where('stock', isLessThanOrEqualTo: AdminConfig.defaultLowStockThreshold)
      .orderBy('stock')
      .limit(10)
      .get();

  return snapshot.docs.map((doc) {
    final data = doc.data();
    final images = data['images'] as List? ?? [];

    return LowStockProduct(
      id: doc.id,
      title: data['name'] as String? ?? 'Unknown Product',
      imageUrl: images.isNotEmpty ? images.first as String : null,
      stock: data['stock'] as int? ?? 0,
      threshold: AdminConfig.defaultLowStockThreshold,
    );
  }).toList();
});

/// Orders per day for chart (last 30 days)
final ordersPerDayProvider = FutureProvider<List<({DateTime date, int count, double revenue})>>((ref) async {
  final firestore = FirebaseFirestore.instance;
  final now = DateTime.now();
  final thirtyDaysAgo = now.subtract(const Duration(days: 30));

  final snapshot = await firestore
      .collection(FirestoreCollections.orders)
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(thirtyDaysAgo))
      .orderBy('createdAt')
      .get();

  // Group by date
  final Map<String, ({int count, double revenue})> dailyData = {};

  for (final doc in snapshot.docs) {
    final data = doc.data();
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
    final dateKey = '${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}';
    final total = (data['total'] as num?)?.toDouble() ?? 0;
    final isPaid = data['paymentStatus'] == 'completed';

    final existing = dailyData[dateKey] ?? (count: 0, revenue: 0.0);
    dailyData[dateKey] = (
      count: existing.count + 1,
      revenue: existing.revenue + (isPaid ? total : 0),
    );
  }

  // Fill in missing days
  final result = <({DateTime date, int count, double revenue})>[];
  for (int i = 29; i >= 0; i--) {
    final date = now.subtract(Duration(days: i));
    final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final data = dailyData[dateKey] ?? (count: 0, revenue: 0.0);
    result.add((date: date, count: data.count, revenue: data.revenue));
  }

  return result;
});
