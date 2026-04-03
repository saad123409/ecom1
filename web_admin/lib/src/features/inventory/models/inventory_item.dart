/// Inventory Feature Models
library;

import 'package:cloud_firestore/cloud_firestore.dart';

/// Inventory item with stock details
class InventoryItem {
  final String productId;
  final String productName;
  final String? productImage;
  final String? sku;
  final String? categoryName;
  final int stock;
  final int reservedStock;
  final int availableStock;
  final int reorderPoint;
  final DateTime lastUpdated;

  const InventoryItem({
    required this.productId,
    required this.productName,
    this.productImage,
    this.sku,
    this.categoryName,
    required this.stock,
    this.reservedStock = 0,
    required this.availableStock,
    this.reorderPoint = 5,
    required this.lastUpdated,
  });

  factory InventoryItem.fromProductDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final stock = data['stock'] ?? 0;
    final reserved = data['reservedStock'] ?? 0;

    return InventoryItem(
      productId: doc.id,
      productName: data['name'] ?? '',
      productImage:
          (data['images'] as List<dynamic>?)?.firstOrNull?.toString(),
      sku: data['sku'],
      categoryName: data['categoryName'],
      stock: stock,
      reservedStock: reserved,
      availableStock: stock - reserved,
      reorderPoint: data['reorderPoint'] ?? 5,
      lastUpdated:
          (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  bool get isLowStock => availableStock <= reorderPoint && availableStock > 0;
  bool get isOutOfStock => availableStock <= 0;
  bool get needsReorder => availableStock <= reorderPoint;
}

/// Inventory log entry
class InventoryLog {
  final String id;
  final String productId;
  final String productName;
  final InventoryAction action;
  final int previousStock;
  final int newStock;
  final int change;
  final String? reason;
  final String? orderId;
  final String? performedBy;
  final DateTime timestamp;

  const InventoryLog({
    required this.id,
    required this.productId,
    required this.productName,
    required this.action,
    required this.previousStock,
    required this.newStock,
    required this.change,
    this.reason,
    this.orderId,
    this.performedBy,
    required this.timestamp,
  });

  factory InventoryLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return InventoryLog(
      id: doc.id,
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      action: InventoryAction.fromString(data['action'] ?? 'adjustment'),
      previousStock: data['previousStock'] ?? 0,
      newStock: data['newStock'] ?? 0,
      change: data['change'] ?? 0,
      reason: data['reason'],
      orderId: data['orderId'],
      performedBy: data['performedBy'],
      timestamp:
          (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'productName': productName,
      'action': action.value,
      'previousStock': previousStock,
      'newStock': newStock,
      'change': change,
      if (reason != null) 'reason': reason,
      if (orderId != null) 'orderId': orderId,
      if (performedBy != null) 'performedBy': performedBy,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}

/// Inventory action types
enum InventoryAction {
  adjustment('adjustment', 'Manual Adjustment'),
  orderPlaced('order_placed', 'Order Placed'),
  orderCancelled('order_cancelled', 'Order Cancelled'),
  restock('restock', 'Restock'),
  return_('return', 'Return'),
  damage('damage', 'Damage'),
  transfer('transfer', 'Transfer'),
  import('import', 'Bulk Import');

  final String value;
  final String label;

  const InventoryAction(this.value, this.label);

  static InventoryAction fromString(String value) {
    return InventoryAction.values.firstWhere(
      (e) => e.value == value,
      orElse: () => InventoryAction.adjustment,
    );
  }
}

/// Stock adjustment request
class StockAdjustment {
  final String productId;
  final int quantity;
  final InventoryAction action;
  final String? reason;

  const StockAdjustment({
    required this.productId,
    required this.quantity,
    required this.action,
    this.reason,
  });
}

/// Inventory filter
class InventoryFilter {
  final String? searchQuery;
  final String? categoryId;
  final bool? isLowStock;
  final bool? isOutOfStock;
  final InventorySortOption sortBy;
  final bool sortDescending;

  const InventoryFilter({
    this.searchQuery,
    this.categoryId,
    this.isLowStock,
    this.isOutOfStock,
    this.sortBy = InventorySortOption.stock,
    this.sortDescending = false,
  });

  InventoryFilter copyWith({
    String? searchQuery,
    String? categoryId,
    bool? isLowStock,
    bool? isOutOfStock,
    InventorySortOption? sortBy,
    bool? sortDescending,
  }) {
    return InventoryFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      categoryId: categoryId ?? this.categoryId,
      isLowStock: isLowStock ?? this.isLowStock,
      isOutOfStock: isOutOfStock ?? this.isOutOfStock,
      sortBy: sortBy ?? this.sortBy,
      sortDescending: sortDescending ?? this.sortDescending,
    );
  }
}

/// Sort options for inventory
enum InventorySortOption {
  name,
  stock,
  lastUpdated,
}
