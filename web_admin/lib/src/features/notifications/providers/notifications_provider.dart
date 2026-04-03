/// Notifications Provider
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/admin_notification.dart';
import '../../orders/models/admin_order.dart';

/// Firestore instance
final _firestore = FirebaseFirestore.instance;

/// Notifications stream provider - listens to recent orders and creates notifications
final notificationsProvider = StreamProvider<List<AdminNotification>>((ref) {
  // Listen to admin_notifications collection
  return _firestore
      .collection('admin_notifications')
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) => AdminNotification.fromFirestore(doc)).toList();
  });
});

/// Unread count provider
final unreadNotificationCountProvider = Provider<int>((ref) {
  final notificationsAsync = ref.watch(notificationsProvider);
  return notificationsAsync.when(
    data: (notifications) => notifications.where((n) => !n.isRead).length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

/// Notifications service for operations
class NotificationsService {
  final FirebaseFirestore _db;

  NotificationsService(this._db);

  /// Create notification for new order
  Future<void> createOrderNotification(AdminOrder order, NotificationType type) async {
    String title;
    String message;

    switch (type) {
      case NotificationType.newOrder:
        title = 'New Order Received!';
        message = 'Order #${order.id.substring(0, 8)} - ₹${order.total.toStringAsFixed(0)} from ${order.customerName ?? order.customerEmail}';
        break;
      case NotificationType.orderConfirmed:
        title = 'Order Confirmed';
        message = 'Order #${order.id.substring(0, 8)} has been confirmed';
        break;
      case NotificationType.orderShipped:
        title = 'Order Shipped';
        message = 'Order #${order.id.substring(0, 8)} is now shipped';
        break;
      case NotificationType.orderOutForDelivery:
        title = 'Out for Delivery';
        message = 'Order #${order.id.substring(0, 8)} is out for delivery';
        break;
      case NotificationType.orderDelivered:
        title = 'Order Delivered';
        message = 'Order #${order.id.substring(0, 8)} has been delivered';
        break;
      case NotificationType.orderCancelled:
        title = 'Order Cancelled';
        message = 'Order #${order.id.substring(0, 8)} has been cancelled';
        break;
      default:
        title = 'Order Update';
        message = 'Order #${order.id.substring(0, 8)} status updated';
    }

    final notification = AdminNotification(
      id: '',
      type: type,
      title: title,
      message: message,
      orderId: order.id,
      orderAmount: order.total,
      customerName: order.customerName ?? order.customerEmail,
      isRead: false,
      createdAt: DateTime.now(),
    );

    await _db.collection('admin_notifications').add(notification.toFirestore());
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    await _db.collection('admin_notifications').doc(notificationId).update({
      'isRead': true,
    });
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    final batch = _db.batch();
    final unreadDocs = await _db
        .collection('admin_notifications')
        .where('isRead', isEqualTo: false)
        .get();

    for (final doc in unreadDocs.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    await batch.commit();
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    await _db.collection('admin_notifications').doc(notificationId).delete();
  }

  /// Delete all notifications
  Future<void> deleteAllNotifications() async {
    final batch = _db.batch();
    final allDocs = await _db.collection('admin_notifications').get();

    for (final doc in allDocs.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }
}

/// Notifications service provider
final notificationsServiceProvider = Provider<NotificationsService>((ref) {
  return NotificationsService(_firestore);
});

/// Orders stream for creating notifications on new orders
/// This listens to orders and creates notifications automatically
final orderNotificationsWatcherProvider = StreamProvider<void>((ref) {
  final service = ref.watch(notificationsServiceProvider);
  
  return _firestore
      .collection('orders')
      .orderBy('createdAt', descending: true)
      .limit(1)
      .snapshots()
      .asyncMap((snapshot) async {
    if (snapshot.docs.isEmpty) return;
    
    final latestOrder = AdminOrder.fromFirestore(snapshot.docs.first);
    final orderCreatedAt = latestOrder.createdAt;
    
    // Only create notification if order was created in last 30 seconds
    final now = DateTime.now();
    if (now.difference(orderCreatedAt).inSeconds < 30) {
      // Check if notification already exists for this order
      final existingNotifications = await _firestore
          .collection('admin_notifications')
          .where('orderId', isEqualTo: latestOrder.id)
          .where('type', isEqualTo: NotificationType.newOrder.value)
          .get();
      
      if (existingNotifications.docs.isEmpty) {
        await service.createOrderNotification(latestOrder, NotificationType.newOrder);
      }
    }
  });
});
