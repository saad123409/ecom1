/// Orders Feature Providers
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/constants.dart';
import '../models/admin_order.dart';

/// Firestore instance
final _firestore = FirebaseFirestore.instance;

/// Order filter state provider
final orderFilterProvider = StateProvider<OrderFilter>((ref) {
  return const OrderFilter();
});

/// Orders list provider with filtering
final ordersProvider = StreamProvider<List<AdminOrder>>((ref) {
  final filter = ref.watch(orderFilterProvider);

  Query<Map<String, dynamic>> query =
      _firestore.collection(FirestoreCollections.orders);

  // Apply filters
  if (filter.status != null) {
    query = query.where('status', isEqualTo: filter.status!.value);
  }

  if (filter.paymentStatus != null) {
    query =
        query.where('paymentStatus', isEqualTo: filter.paymentStatus!.value);
  }

  if (filter.startDate != null) {
    query = query.where('createdAt',
        isGreaterThanOrEqualTo: Timestamp.fromDate(filter.startDate!));
  }

  if (filter.endDate != null) {
    query = query.where('createdAt',
        isLessThanOrEqualTo: Timestamp.fromDate(filter.endDate!));
  }

  // Sort
  String sortField;
  switch (filter.sortBy) {
    case OrderSortOption.createdAt:
      sortField = 'createdAt';
    case OrderSortOption.total:
      sortField = 'total';
    case OrderSortOption.status:
      sortField = 'status';
  }
  query = query.orderBy(sortField, descending: filter.sortDescending);

  return query.snapshots().map((snapshot) {
    var orders =
        snapshot.docs.map((doc) => AdminOrder.fromFirestore(doc)).toList();

    // Client-side filtering for complex queries
    if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
      final searchLower = filter.searchQuery!.toLowerCase();
      orders = orders
          .where((o) =>
              o.id.toLowerCase().contains(searchLower) ||
              o.customerEmail.toLowerCase().contains(searchLower) ||
              (o.customerName?.toLowerCase().contains(searchLower) ?? false) ||
              (o.trackingNumber?.toLowerCase().contains(searchLower) ?? false))
          .toList();
    }

    if (filter.minTotal != null) {
      orders = orders.where((o) => o.total >= filter.minTotal!).toList();
    }

    if (filter.maxTotal != null) {
      orders = orders.where((o) => o.total <= filter.maxTotal!).toList();
    }

    return orders;
  });
});

/// Single order provider
final orderProvider =
    StreamProvider.family<AdminOrder?, String>((ref, orderId) {
  return _firestore
      .collection(FirestoreCollections.orders)
      .doc(orderId)
      .snapshots()
      .map((doc) {
    if (!doc.exists) return null;
    return AdminOrder.fromFirestore(doc);
  });
});

/// Orders service for operations
class OrdersService {
  final FirebaseFirestore _db;

  OrdersService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  /// Update order status
  Future<void> updateStatus(String orderId, OrderStatus newStatus) async {
    await _db.collection(FirestoreCollections.orders).doc(orderId).update({
      'status': newStatus.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Create notification for status change
    await _createStatusNotification(orderId, newStatus);

    // Log status change
    await _db.collection('order_history').add({
      'orderId': orderId,
      'action': 'status_update',
      'newStatus': newStatus.value,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// Update payment status
  Future<void> updatePaymentStatus(
      String orderId, PaymentStatus newStatus) async {
    await _db.collection(FirestoreCollections.orders).doc(orderId).update({
      'paymentStatus': newStatus.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Add tracking number
  Future<void> addTrackingNumber(
      String orderId, String trackingNumber) async {
    await _db.collection(FirestoreCollections.orders).doc(orderId).update({
      'trackingNumber': trackingNumber,
      'status': OrderStatus.shipped.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Add order notes
  Future<void> addNotes(String orderId, String notes) async {
    await _db.collection(FirestoreCollections.orders).doc(orderId).update({
      'notes': notes,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Cancel order
  Future<void> cancelOrder(String orderId, {String? reason}) async {
    final batch = _db.batch();

    // Update order
    final orderRef =
        _db.collection(FirestoreCollections.orders).doc(orderId);
    batch.update(orderRef, {
      'status': OrderStatus.cancelled.value,
      'cancellationReason': reason,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Restore inventory
    final orderDoc = await orderRef.get();
    if (orderDoc.exists) {
      final order = AdminOrder.fromFirestore(orderDoc);
      for (final item in order.items) {
        final productRef = _db
            .collection(AppConstants.productsCollection)
            .doc(item.productId);
        batch.update(productRef, {
          'stock': FieldValue.increment(item.quantity),
        });
      }
    }

    await batch.commit();
  }

  /// Process refund
  Future<void> processRefund(String orderId) async {
    await _db.collection(FirestoreCollections.orders).doc(orderId).update({
      'status': OrderStatus.refunded.value,
      'paymentStatus': PaymentStatus.refunded.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Get order history
  Future<List<Map<String, dynamic>>> getOrderHistory(String orderId) async {
    final snapshot = await _db
        .collection('order_history')
        .where('orderId', isEqualTo: orderId)
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  /// Create notification for status change
  Future<void> _createStatusNotification(String orderId, OrderStatus newStatus) async {
    // Get order details
    final orderDoc = await _db.collection(FirestoreCollections.orders).doc(orderId).get();
    if (!orderDoc.exists) return;
    
    final order = AdminOrder.fromFirestore(orderDoc);
    
    String notificationType;
    String title;
    String message;

    switch (newStatus) {
      case OrderStatus.confirmed:
        notificationType = 'order_confirmed';
        title = 'Order Confirmed';
        message = 'Order #${orderId.substring(0, 8)} has been confirmed';
        break;
      case OrderStatus.processing:
        notificationType = 'order_processing';
        title = 'Order Processing';
        message = 'Order #${orderId.substring(0, 8)} is being processed';
        break;
      case OrderStatus.shipped:
        notificationType = 'order_shipped';
        title = 'Order Shipped';
        message = 'Order #${orderId.substring(0, 8)} has been shipped';
        break;
      case OrderStatus.outForDelivery:
        notificationType = 'order_out_for_delivery';
        title = 'Out for Delivery';
        message = 'Order #${orderId.substring(0, 8)} is out for delivery';
        break;
      case OrderStatus.delivered:
        notificationType = 'order_delivered';
        title = 'Order Delivered';
        message = 'Order #${orderId.substring(0, 8)} has been delivered to ${order.customerName ?? 'customer'}';
        break;
      case OrderStatus.cancelled:
        notificationType = 'order_cancelled';
        title = 'Order Cancelled';
        message = 'Order #${orderId.substring(0, 8)} has been cancelled';
        break;
      case OrderStatus.refunded:
        notificationType = 'order_refunded';
        title = 'Order Refunded';
        message = 'Order #${orderId.substring(0, 8)} has been refunded';
        break;
      default:
        return; // Don't create notification for pending status
    }

    await _db.collection('admin_notifications').add({
      'type': notificationType,
      'title': title,
      'message': message,
      'orderId': orderId,
      'orderAmount': order.total,
      'customerName': order.customerName ?? order.customerEmail,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}

/// Orders service provider
final ordersServiceProvider = Provider<OrdersService>((ref) {
  return OrdersService();
});

/// Selected orders for bulk operations
final selectedOrdersProvider = StateProvider<Set<String>>((ref) {
  return {};
});

/// Order stats provider
final orderStatsProvider = FutureProvider<OrderStats>((ref) async {
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final startOfWeek = startOfDay.subtract(Duration(days: now.weekday - 1));
  final startOfMonth = DateTime(now.year, now.month, 1);

  final snapshot =
      await _firestore.collection(FirestoreCollections.orders).get();

  int totalOrders = 0;
  int pendingOrders = 0;
  int processingOrders = 0;
  int completedOrders = 0;
  int cancelledOrders = 0;
  double totalRevenue = 0;
  double todayRevenue = 0;
  double weekRevenue = 0;
  double monthRevenue = 0;

  for (final doc in snapshot.docs) {
    final data = doc.data();
    final status = OrderStatus.fromString(data['status'] ?? 'pending');
    final total = (data['total'] ?? 0).toDouble();
    final createdAt =
        (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

    totalOrders++;
    totalRevenue += total;

    switch (status) {
      case OrderStatus.pending:
      case OrderStatus.confirmed:
        pendingOrders++;
      case OrderStatus.processing:
      case OrderStatus.shipped:
      case OrderStatus.outForDelivery:
        processingOrders++;
      case OrderStatus.delivered:
        completedOrders++;
      case OrderStatus.cancelled:
      case OrderStatus.refunded:
        cancelledOrders++;
    }

    if (createdAt.isAfter(startOfDay)) {
      todayRevenue += total;
    }
    if (createdAt.isAfter(startOfWeek)) {
      weekRevenue += total;
    }
    if (createdAt.isAfter(startOfMonth)) {
      monthRevenue += total;
    }
  }

  return OrderStats(
    totalOrders: totalOrders,
    pendingOrders: pendingOrders,
    processingOrders: processingOrders,
    completedOrders: completedOrders,
    cancelledOrders: cancelledOrders,
    totalRevenue: totalRevenue,
    todayRevenue: todayRevenue,
    weekRevenue: weekRevenue,
    monthRevenue: monthRevenue,
  );
});

/// Order statistics
class OrderStats {
  final int totalOrders;
  final int pendingOrders;
  final int processingOrders;
  final int completedOrders;
  final int cancelledOrders;
  final double totalRevenue;
  final double todayRevenue;
  final double weekRevenue;
  final double monthRevenue;

  const OrderStats({
    required this.totalOrders,
    required this.pendingOrders,
    required this.processingOrders,
    required this.completedOrders,
    required this.cancelledOrders,
    required this.totalRevenue,
    required this.todayRevenue,
    required this.weekRevenue,
    required this.monthRevenue,
  });
}
