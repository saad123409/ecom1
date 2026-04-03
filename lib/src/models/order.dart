/// Order Model - Represents a customer order
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/config/app_constants.dart';
import 'cart_item.dart';
import 'user.dart';

/// Helper function to parse DateTime from Timestamp or String
DateTime? _parseDateTime(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is String) {
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }
  return null;
}

/// Order Item - A product within an order
class OrderItem {
  final String productId;
  final String title;
  final String? imageUrl;
  final double price;
  final int quantity;
  final String? variantId;
  final String? variantName;

  const OrderItem({
    required this.productId,
    required this.title,
    this.imageUrl,
    required this.price,
    required this.quantity,
    this.variantId,
    this.variantName,
  });

  /// Create OrderItem from CartItem
  factory OrderItem.fromCartItem(CartItem cartItem) {
    return OrderItem(
      productId: cartItem.productId,
      title: cartItem.title,
      imageUrl: cartItem.imageUrl,
      price: cartItem.price,
      quantity: cartItem.quantity,
      variantId: cartItem.variantId,
      variantName: cartItem.variantName,
    );
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      imageUrl: map['imageUrl'] as String?,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      quantity: map['quantity'] as int? ?? 1,
      variantId: map['variantId'] as String?,
      variantName: map['variantName'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'title': title,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
      'variantId': variantId,
      'variantName': variantName,
    };
  }

  double get totalPrice => price * quantity;
}

/// Order Timeline Event
class OrderTimelineEvent {
  final OrderStatus status;
  final DateTime timestamp;
  final String? description;
  final String? location;

  const OrderTimelineEvent({
    required this.status,
    required this.timestamp,
    this.description,
    this.location,
  });

  factory OrderTimelineEvent.fromMap(Map<String, dynamic> map) {
    return OrderTimelineEvent(
      status: OrderStatus.fromString(map['status'] as String? ?? 'pending'),
      timestamp: _parseDateTime(map['timestamp']) ?? DateTime.now(),
      description: map['description'] as String?,
      location: map['location'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'status': status.name,
      'timestamp': Timestamp.fromDate(timestamp),
      'description': description,
      'location': location,
    };
  }
}

/// Main Order model
class Order {
  final String orderId;
  final String uid;
  final List<OrderItem> items;
  final double subtotal;
  final double shippingCost;
  final double? discount;
  final String? couponCode;
  final double totalAmount;
  final PaymentStatus paymentStatus;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final Address shippingAddress;
  final OrderStatus status;
  final List<OrderTimelineEvent> timeline;
  final String? trackingNumber;
  final String? courierPartner;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? expectedDelivery;

  const Order({
    required this.orderId,
    required this.uid,
    required this.items,
    required this.subtotal,
    required this.shippingCost,
    this.discount,
    this.couponCode,
    required this.totalAmount,
    required this.paymentStatus,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    required this.shippingAddress,
    required this.status,
    this.timeline = const [],
    this.trackingNumber,
    this.courierPartner,
    this.notes,
    required this.createdAt,
    this.updatedAt,
    this.expectedDelivery,
  });

  /// Create Order from Firestore document
  factory Order.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Order.fromMap(data, doc.id);
  }

  /// Create Order from Map
  factory Order.fromMap(Map<String, dynamic> map, [String? orderId]) {
    return Order(
      orderId: orderId ?? map['orderId'] as String? ?? '',
      uid: map['uid'] as String? ?? '',
      items: (map['items'] as List?)
              ?.map((i) => OrderItem.fromMap(i as Map<String, dynamic>))
              .toList() ??
          [],
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      shippingCost: (map['shippingCost'] as num?)?.toDouble() ?? 0.0,
      discount: (map['discount'] as num?)?.toDouble(),
      couponCode: map['couponCode'] as String?,
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paymentStatus:
          PaymentStatus.fromString(map['paymentStatus'] as String? ?? 'pending'),
      razorpayOrderId: map['razorpayOrderId'] as String?,
      razorpayPaymentId: map['razorpayPaymentId'] as String?,
      shippingAddress: Address.fromMap(
          map['shippingAddress'] as Map<String, dynamic>? ?? {}),
      status: OrderStatus.fromString(map['status'] as String? ?? 'pending'),
      timeline: (map['timeline'] as List?)
              ?.map(
                  (t) => OrderTimelineEvent.fromMap(t as Map<String, dynamic>))
              .toList() ??
          [],
      trackingNumber: map['trackingNumber'] as String?,
      courierPartner: map['courierPartner'] as String?,
      notes: map['notes'] as String?,
      createdAt: _parseDateTime(map['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDateTime(map['updatedAt']),
      expectedDelivery: _parseDateTime(map['expectedDelivery']),
    );
  }

  /// Convert Order to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'uid': uid,
      'items': items.map((i) => i.toMap()).toList(),
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'discount': discount,
      'couponCode': couponCode,
      'totalAmount': totalAmount,
      'paymentStatus': paymentStatus.name,
      'razorpayOrderId': razorpayOrderId,
      'razorpayPaymentId': razorpayPaymentId,
      'shippingAddress': shippingAddress.toMap(),
      'status': status.name,
      'timeline': timeline.map((t) => t.toMap()).toList(),
      'trackingNumber': trackingNumber,
      'courierPartner': courierPartner,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'expectedDelivery':
          expectedDelivery != null ? Timestamp.fromDate(expectedDelivery!) : null,
    };
  }

  /// Get total item count
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// Check if order can be cancelled
  /// Order can only be cancelled before shipping
  /// Once shipped, order cannot be cancelled
  bool get canBeCancelled =>
      status == OrderStatus.pending || 
      status == OrderStatus.confirmed ||
      status == OrderStatus.packed;

  /// Check if order is completed
  bool get isCompleted =>
      status == OrderStatus.delivered ||
      status == OrderStatus.cancelled ||
      status == OrderStatus.returned;

  /// Get display order ID (shortened)
  String get displayOrderId {
    if (orderId.length > 12) {
      return '#${orderId.substring(0, 8).toUpperCase()}';
    }
    return '#${orderId.toUpperCase()}';
  }

  /// Get latest timeline event
  OrderTimelineEvent? get latestTimelineEvent {
    if (timeline.isEmpty) return null;
    return timeline.reduce((a, b) =>
        a.timestamp.isAfter(b.timestamp) ? a : b);
  }

  Order copyWith({
    String? orderId,
    String? uid,
    List<OrderItem>? items,
    double? subtotal,
    double? shippingCost,
    double? discount,
    String? couponCode,
    double? totalAmount,
    PaymentStatus? paymentStatus,
    String? razorpayOrderId,
    String? razorpayPaymentId,
    Address? shippingAddress,
    OrderStatus? status,
    List<OrderTimelineEvent>? timeline,
    String? trackingNumber,
    String? courierPartner,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? expectedDelivery,
  }) {
    return Order(
      orderId: orderId ?? this.orderId,
      uid: uid ?? this.uid,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      shippingCost: shippingCost ?? this.shippingCost,
      discount: discount ?? this.discount,
      couponCode: couponCode ?? this.couponCode,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      razorpayOrderId: razorpayOrderId ?? this.razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId ?? this.razorpayPaymentId,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      status: status ?? this.status,
      timeline: timeline ?? this.timeline,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      courierPartner: courierPartner ?? this.courierPartner,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      expectedDelivery: expectedDelivery ?? this.expectedDelivery,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Order && other.orderId == orderId;
  }

  @override
  int get hashCode => orderId.hashCode;

  @override
  String toString() =>
      'Order(orderId: $orderId, status: ${status.name}, total: $totalAmount)';
}
