/// Orders Feature Models
library;

import 'package:cloud_firestore/cloud_firestore.dart';

/// Order model for admin operations
class AdminOrder {
  final String id;
  final String customerId;
  final String customerEmail;
  final String? customerName;
  final String? customerPhone;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final List<OrderItem> items;
  final double subtotal;
  final double discount;
  final double shipping;
  final double tax;
  final double total;
  final ShippingAddress? shippingAddress;
  final BillingAddress? billingAddress;
  final String? couponCode;
  final String? notes;
  final String? trackingNumber;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AdminOrder({
    required this.id,
    required this.customerId,
    required this.customerEmail,
    this.customerName,
    this.customerPhone,
    required this.status,
    required this.paymentStatus,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.tax,
    required this.total,
    this.shippingAddress,
    this.billingAddress,
    this.couponCode,
    this.notes,
    this.trackingNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AdminOrder.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AdminOrder(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      customerEmail: data['customerEmail'] ?? '',
      customerName: data['customerName'],
      customerPhone: data['customerPhone'],
      status: OrderStatus.fromString(data['status'] ?? 'pending'),
      paymentStatus:
          PaymentStatus.fromString(data['paymentStatus'] ?? 'pending'),
      items: (data['items'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      subtotal: (data['subtotal'] ?? 0).toDouble(),
      discount: (data['discount'] ?? 0).toDouble(),
      shipping: (data['shipping'] ?? 0).toDouble(),
      tax: (data['tax'] ?? 0).toDouble(),
      total: (data['total'] ?? 0).toDouble(),
      shippingAddress: data['shippingAddress'] != null
          ? ShippingAddress.fromMap(
              data['shippingAddress'] as Map<String, dynamic>)
          : null,
      billingAddress: data['billingAddress'] != null
          ? BillingAddress.fromMap(
              data['billingAddress'] as Map<String, dynamic>)
          : null,
      couponCode: data['couponCode'],
      notes: data['notes'],
      trackingNumber: data['trackingNumber'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'customerId': customerId,
      'customerEmail': customerEmail,
      if (customerName != null) 'customerName': customerName,
      if (customerPhone != null) 'customerPhone': customerPhone,
      'status': status.value,
      'paymentStatus': paymentStatus.value,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'discount': discount,
      'shipping': shipping,
      'tax': tax,
      'total': total,
      if (shippingAddress != null) 'shippingAddress': shippingAddress!.toMap(),
      if (billingAddress != null) 'billingAddress': billingAddress!.toMap(),
      if (couponCode != null) 'couponCode': couponCode,
      if (notes != null) 'notes': notes,
      if (trackingNumber != null) 'trackingNumber': trackingNumber,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  AdminOrder copyWith({
    String? id,
    String? customerId,
    String? customerEmail,
    String? customerName,
    String? customerPhone,
    OrderStatus? status,
    PaymentStatus? paymentStatus,
    List<OrderItem>? items,
    double? subtotal,
    double? discount,
    double? shipping,
    double? tax,
    double? total,
    ShippingAddress? shippingAddress,
    BillingAddress? billingAddress,
    String? couponCode,
    String? notes,
    String? trackingNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AdminOrder(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerEmail: customerEmail ?? this.customerEmail,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      shipping: shipping ?? this.shipping,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      billingAddress: billingAddress ?? this.billingAddress,
      couponCode: couponCode ?? this.couponCode,
      notes: notes ?? this.notes,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Total items count
  int get itemsCount => items.fold(0, (sum, item) => sum + item.quantity);
}

/// Order status enum
enum OrderStatus {
  pending('pending', 'Pending'),
  confirmed('confirmed', 'Confirmed'),
  processing('processing', 'Processing'),
  shipped('shipped', 'Shipped'),
  outForDelivery('outForDelivery', 'Out for Delivery'),
  delivered('delivered', 'Delivered'),
  cancelled('cancelled', 'Cancelled'),
  refunded('refunded', 'Refunded');

  final String value;
  final String label;

  const OrderStatus(this.value, this.label);

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => OrderStatus.pending,
    );
  }

  bool get isActive =>
      this == pending || this == confirmed || this == processing;
  bool get isCompleted => this == delivered;
  bool get isCancelled => this == cancelled || this == refunded;
  bool get isShipped => this == shipped;
  bool get isOutForDelivery => this == outForDelivery;
  bool get isDelivered => this == delivered;
  
  /// Check if order can be cancelled (only before shipping)
  bool get canBeCancelled => 
      this == pending || this == confirmed || this == processing;
}

/// Payment status enum
enum PaymentStatus {
  pending('pending', 'Pending'),
  paid('paid', 'Paid'),
  failed('failed', 'Failed'),
  refunded('refunded', 'Refunded');

  final String value;
  final String label;

  const PaymentStatus(this.value, this.label);

  static PaymentStatus fromString(String value) {
    return PaymentStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}

/// Order item model
class OrderItem {
  final String productId;
  final String productName;
  final String? productImage;
  final String? variantId;
  final String? variantName;
  final int quantity;
  final double unitPrice;
  final double total;

  const OrderItem({
    required this.productId,
    required this.productName,
    this.productImage,
    this.variantId,
    this.variantName,
    required this.quantity,
    required this.unitPrice,
    required this.total,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productImage: map['productImage'],
      variantId: map['variantId'],
      variantName: map['variantName'],
      quantity: map['quantity'] ?? 0,
      unitPrice: (map['unitPrice'] ?? 0).toDouble(),
      total: (map['total'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      if (productImage != null) 'productImage': productImage,
      if (variantId != null) 'variantId': variantId,
      if (variantName != null) 'variantName': variantName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'total': total,
    };
  }
}

/// Shipping address model
class ShippingAddress {
  final String fullName;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final String? phone;

  const ShippingAddress({
    required this.fullName,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.phone,
  });

  factory ShippingAddress.fromMap(Map<String, dynamic> map) {
    return ShippingAddress(
      fullName: map['fullName'] ?? '',
      addressLine1: map['addressLine1'] ?? '',
      addressLine2: map['addressLine2'],
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      postalCode: map['postalCode'] ?? '',
      country: map['country'] ?? '',
      phone: map['phone'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'addressLine1': addressLine1,
      if (addressLine2 != null) 'addressLine2': addressLine2,
      'city': city,
      'state': state,
      'postalCode': postalCode,
      'country': country,
      if (phone != null) 'phone': phone,
    };
  }

  String get formatted =>
      '$addressLine1${addressLine2 != null ? ', $addressLine2' : ''}\n$city, $state $postalCode\n$country';
}

/// Billing address model
class BillingAddress extends ShippingAddress {
  const BillingAddress({
    required super.fullName,
    required super.addressLine1,
    super.addressLine2,
    required super.city,
    required super.state,
    required super.postalCode,
    required super.country,
    super.phone,
  });

  factory BillingAddress.fromMap(Map<String, dynamic> map) {
    return BillingAddress(
      fullName: map['fullName'] ?? '',
      addressLine1: map['addressLine1'] ?? '',
      addressLine2: map['addressLine2'],
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      postalCode: map['postalCode'] ?? '',
      country: map['country'] ?? '',
      phone: map['phone'],
    );
  }
}

/// Order filter options
class OrderFilter {
  final String? searchQuery;
  final OrderStatus? status;
  final PaymentStatus? paymentStatus;
  final DateTime? startDate;
  final DateTime? endDate;
  final double? minTotal;
  final double? maxTotal;
  final OrderSortOption sortBy;
  final bool sortDescending;

  const OrderFilter({
    this.searchQuery,
    this.status,
    this.paymentStatus,
    this.startDate,
    this.endDate,
    this.minTotal,
    this.maxTotal,
    this.sortBy = OrderSortOption.createdAt,
    this.sortDescending = true,
  });

  OrderFilter copyWith({
    String? searchQuery,
    OrderStatus? status,
    PaymentStatus? paymentStatus,
    DateTime? startDate,
    DateTime? endDate,
    double? minTotal,
    double? maxTotal,
    OrderSortOption? sortBy,
    bool? sortDescending,
  }) {
    return OrderFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      minTotal: minTotal ?? this.minTotal,
      maxTotal: maxTotal ?? this.maxTotal,
      sortBy: sortBy ?? this.sortBy,
      sortDescending: sortDescending ?? this.sortDescending,
    );
  }
}

/// Sort options for orders
enum OrderSortOption {
  createdAt,
  total,
  status,
}
