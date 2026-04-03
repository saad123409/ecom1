/// Admin Notification Model
library;

import 'package:cloud_firestore/cloud_firestore.dart';

/// Notification type enum
enum NotificationType {
  newOrder('new_order', 'New Order'),
  orderConfirmed('order_confirmed', 'Order Confirmed'),
  orderShipped('order_shipped', 'Order Shipped'),
  orderOutForDelivery('order_out_for_delivery', 'Out for Delivery'),
  orderDelivered('order_delivered', 'Order Delivered'),
  orderCancelled('order_cancelled', 'Order Cancelled'),
  lowStock('low_stock', 'Low Stock'),
  newReview('new_review', 'New Review');

  final String value;
  final String label;

  const NotificationType(this.value, this.label);

  static NotificationType fromString(String value) {
    return NotificationType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => NotificationType.newOrder,
    );
  }
}

/// Admin notification model
class AdminNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final String? orderId;
  final String? productId;
  final double? orderAmount;
  final String? customerName;
  final bool isRead;
  final DateTime createdAt;

  const AdminNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.orderId,
    this.productId,
    this.orderAmount,
    this.customerName,
    required this.isRead,
    required this.createdAt,
  });

  factory AdminNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AdminNotification(
      id: doc.id,
      type: NotificationType.fromString(data['type'] ?? 'new_order'),
      title: data['title'] ?? '',
      message: data['message'] ?? '',
      orderId: data['orderId'],
      productId: data['productId'],
      orderAmount: (data['orderAmount'] ?? 0).toDouble(),
      customerName: data['customerName'],
      isRead: data['isRead'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'type': type.value,
      'title': title,
      'message': message,
      if (orderId != null) 'orderId': orderId,
      if (productId != null) 'productId': productId,
      if (orderAmount != null) 'orderAmount': orderAmount,
      if (customerName != null) 'customerName': customerName,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AdminNotification copyWith({
    String? id,
    NotificationType? type,
    String? title,
    String? message,
    String? orderId,
    String? productId,
    double? orderAmount,
    String? customerName,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AdminNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      orderAmount: orderAmount ?? this.orderAmount,
      customerName: customerName ?? this.customerName,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Get icon for notification type
  String get icon {
    switch (type) {
      case NotificationType.newOrder:
        return '🛒';
      case NotificationType.orderConfirmed:
        return '✅';
      case NotificationType.orderShipped:
        return '📦';
      case NotificationType.orderOutForDelivery:
        return '🚚';
      case NotificationType.orderDelivered:
        return '✓';
      case NotificationType.orderCancelled:
        return '❌';
      case NotificationType.lowStock:
        return '⚠️';
      case NotificationType.newReview:
        return '⭐';
    }
  }

  /// Get time ago string
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
