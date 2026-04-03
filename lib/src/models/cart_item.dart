/// Cart Item Model - Represents an item in the shopping cart
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'product.dart';

/// Cart Item model
class CartItem {
  final String id;
  final String productId;
  final String title;
  final String? imageUrl;
  final double price;
  final double? mrp;
  final int quantity;
  final String? variantId;
  final String? variantName;
  final bool codAvailable;  // Cash on Delivery availability
  final DateTime addedAt;

  const CartItem({
    required this.id,
    required this.productId,
    required this.title,
    this.imageUrl,
    required this.price,
    this.mrp,
    required this.quantity,
    this.variantId,
    this.variantName,
    this.codAvailable = true,
    required this.addedAt,
  });

  /// Create CartItem from a Product
  factory CartItem.fromProduct(
    Product product, {
    int quantity = 1,
    ProductVariant? variant,
  }) {
    final effectivePrice = variant?.priceModifier != null
        ? product.price + variant!.priceModifier!
        : product.price;

    return CartItem(
      id: '${product.id}_${variant?.id ?? 'default'}',
      productId: product.id,
      title: product.title,
      imageUrl: product.primaryImage,
      price: effectivePrice,
      mrp: product.mrp,
      quantity: quantity,
      variantId: variant?.id,
      variantName: variant?.name,
      codAvailable: product.codAvailable,
      addedAt: DateTime.now(),
    );
  }

  /// Create CartItem from Map
  factory CartItem.fromMap(Map<String, dynamic> map) {
    // Handle addedAt which could be Timestamp, String, or null
    DateTime parsedAddedAt;
    final addedAtValue = map['addedAt'];
    if (addedAtValue is Timestamp) {
      parsedAddedAt = addedAtValue.toDate();
    } else if (addedAtValue is String) {
      parsedAddedAt = DateTime.tryParse(addedAtValue) ?? DateTime.now();
    } else {
      parsedAddedAt = DateTime.now();
    }
    
    return CartItem(
      id: map['id'] as String? ?? '',
      productId: map['productId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      imageUrl: map['imageUrl'] as String?,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      mrp: (map['mrp'] as num?)?.toDouble(),
      quantity: map['quantity'] as int? ?? 1,
      variantId: map['variantId'] as String?,
      variantName: map['variantName'] as String?,
      codAvailable: map['codAvailable'] as bool? ?? true,
      addedAt: parsedAddedAt,
    );
  }

  /// Convert CartItem to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'title': title,
      'imageUrl': imageUrl,
      'price': price,
      'mrp': mrp,
      'quantity': quantity,
      'variantId': variantId,
      'variantName': variantName,
      'codAvailable': codAvailable,
      'addedAt': Timestamp.fromDate(addedAt),
    };
  }

  /// Convert CartItem to JSON-safe Map (for local storage)
  Map<String, dynamic> toJsonMap() {
    return {
      'id': id,
      'productId': productId,
      'title': title,
      'imageUrl': imageUrl,
      'price': price,
      'mrp': mrp,
      'quantity': quantity,
      'variantId': variantId,
      'variantName': variantName,
      'codAvailable': codAvailable,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  /// Get total price for this item
  double get totalPrice => price * quantity;

  /// Get total MRP for this item (if available)
  double? get totalMrp => mrp != null ? mrp! * quantity : null;

  /// Get savings amount
  double get savings {
    if (mrp == null || mrp! <= price) return 0;
    return (mrp! - price) * quantity;
  }

  /// Get discount percentage
  int? get discountPercentage {
    if (mrp == null || mrp! <= price) return null;
    return (((mrp! - price) / mrp!) * 100).round();
  }

  /// Update quantity
  CartItem updateQuantity(int newQuantity) {
    return CartItem(
      id: id,
      productId: productId,
      title: title,
      imageUrl: imageUrl,
      price: price,
      mrp: mrp,
      quantity: newQuantity,
      variantId: variantId,
      variantName: variantName,
      codAvailable: codAvailable,
      addedAt: addedAt,
    );
  }

  CartItem copyWith({
    String? id,
    String? productId,
    String? title,
    String? imageUrl,
    double? price,
    double? mrp,
    int? quantity,
    String? variantId,
    String? variantName,
    bool? codAvailable,
    DateTime? addedAt,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      title: title ?? this.title,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      mrp: mrp ?? this.mrp,
      quantity: quantity ?? this.quantity,
      variantId: variantId ?? this.variantId,
      variantName: variantName ?? this.variantName,
      codAvailable: codAvailable ?? this.codAvailable,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'CartItem(id: $id, title: $title, quantity: $quantity, price: $price)';
}

/// Cart model - Collection of cart items
class Cart {
  final String? uid;
  final List<CartItem> items;
  final DateTime? lastUpdated;

  const Cart({
    this.uid,
    this.items = const [],
    this.lastUpdated,
  });

  /// Create Cart from Map
  factory Cart.fromMap(Map<String, dynamic> map, [String? uid]) {
    return Cart(
      uid: uid ?? map['uid'] as String?,
      items: (map['items'] as List?)
              ?.map((i) => CartItem.fromMap(i as Map<String, dynamic>))
              .toList() ??
          [],
      lastUpdated: (map['lastUpdated'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert Cart to Map
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'items': items.map((i) => i.toMap()).toList(),
      'lastUpdated': Timestamp.now(),
    };
  }

  /// Get total item count
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// Get unique product count
  int get uniqueItemCount => items.length;

  /// Get subtotal (sum of all item prices)
  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Get total MRP
  double get totalMrp =>
      items.fold(0.0, (sum, item) => sum + (item.totalMrp ?? item.totalPrice));

  /// Get total savings
  double get totalSavings => items.fold(0.0, (sum, item) => sum + item.savings);

  /// Check if cart is empty
  bool get isEmpty => items.isEmpty;

  /// Check if cart is not empty
  bool get isNotEmpty => items.isNotEmpty;

  /// Add item to cart
  Cart addItem(CartItem item) {
    final existingIndex = items.indexWhere((i) => i.id == item.id);
    if (existingIndex >= 0) {
      final updatedItems = List<CartItem>.from(items);
      updatedItems[existingIndex] = updatedItems[existingIndex]
          .updateQuantity(updatedItems[existingIndex].quantity + item.quantity);
      return Cart(uid: uid, items: updatedItems, lastUpdated: DateTime.now());
    }
    return Cart(
      uid: uid,
      items: [...items, item],
      lastUpdated: DateTime.now(),
    );
  }

  /// Remove item from cart
  Cart removeItem(String itemId) {
    return Cart(
      uid: uid,
      items: items.where((i) => i.id != itemId).toList(),
      lastUpdated: DateTime.now(),
    );
  }

  /// Update item quantity
  Cart updateItemQuantity(String itemId, int quantity) {
    if (quantity <= 0) return removeItem(itemId);
    return Cart(
      uid: uid,
      items: items.map((item) {
        if (item.id == itemId) {
          return item.updateQuantity(quantity);
        }
        return item;
      }).toList(),
      lastUpdated: DateTime.now(),
    );
  }

  /// Clear cart
  Cart clear() {
    return Cart(uid: uid, items: [], lastUpdated: DateTime.now());
  }

  /// Get item by id
  CartItem? getItem(String itemId) {
    try {
      return items.firstWhere((i) => i.id == itemId);
    } catch (_) {
      return null;
    }
  }

  /// Check if product exists in cart
  bool containsProduct(String productId) {
    return items.any((item) => item.productId == productId);
  }

  Cart copyWith({
    String? uid,
    List<CartItem>? items,
    DateTime? lastUpdated,
  }) {
    return Cart(
      uid: uid ?? this.uid,
      items: items ?? this.items,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
