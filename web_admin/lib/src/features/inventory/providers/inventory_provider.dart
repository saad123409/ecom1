/// Inventory Feature Providers
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/constants.dart';
import '../models/inventory_item.dart';

/// Firestore instance
final _firestore = FirebaseFirestore.instance;

/// Inventory filter state provider
final inventoryFilterProvider = StateProvider<InventoryFilter>((ref) {
  return const InventoryFilter();
});

/// Inventory items provider with filtering
final inventoryProvider = StreamProvider<List<InventoryItem>>((ref) {
  final filter = ref.watch(inventoryFilterProvider);

  Query<Map<String, dynamic>> query =
      _firestore.collection(AppConstants.productsCollection);

  // Sort
  String sortField;
  switch (filter.sortBy) {
    case InventorySortOption.name:
      sortField = 'name';
    case InventorySortOption.stock:
      sortField = 'stock';
    case InventorySortOption.lastUpdated:
      sortField = 'updatedAt';
  }
  query = query.orderBy(sortField, descending: filter.sortDescending);

  return query.snapshots().map((snapshot) {
    var items = snapshot.docs
        .map((doc) => InventoryItem.fromProductDoc(doc))
        .toList();

    // Client-side filtering
    if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
      final searchLower = filter.searchQuery!.toLowerCase();
      items = items
          .where((i) =>
              i.productName.toLowerCase().contains(searchLower) ||
              (i.sku?.toLowerCase().contains(searchLower) ?? false))
          .toList();
    }

    if (filter.isLowStock == true) {
      items = items.where((i) => i.isLowStock).toList();
    }

    if (filter.isOutOfStock == true) {
      items = items.where((i) => i.isOutOfStock).toList();
    }

    if (filter.categoryId != null && filter.categoryId!.isNotEmpty) {
      // Would need category data in product
    }

    return items;
  });
});

/// Inventory logs provider
final inventoryLogsProvider =
    StreamProvider.family<List<InventoryLog>, String?>((ref, productId) {
  Query<Map<String, dynamic>> query =
      _firestore.collection(AppConstants.inventoryLogsCollection);

  if (productId != null) {
    query = query.where('productId', isEqualTo: productId);
  }

  query = query.orderBy('timestamp', descending: true).limit(100);

  return query.snapshots().map((snapshot) {
    return snapshot.docs
        .map((doc) => InventoryLog.fromFirestore(doc))
        .toList();
  });
});

/// Inventory service
class InventoryService {
  final FirebaseFirestore _db;

  InventoryService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  /// Adjust stock for a single product
  Future<void> adjustStock({
    required String productId,
    required int newStock,
    required InventoryAction action,
    String? reason,
    String? performedBy,
  }) async {
    // Get current stock
    final productDoc = await _db
        .collection(AppConstants.productsCollection)
        .doc(productId)
        .get();

    if (!productDoc.exists) {
      throw Exception('Product not found');
    }

    final productData = productDoc.data()!;
    final previousStock = productData['stock'] ?? 0;
    final productName = productData['name'] ?? '';

    final batch = _db.batch();

    // Update product stock
    batch.update(productDoc.reference, {
      'stock': newStock,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Log the change
    final logRef =
        _db.collection(AppConstants.inventoryLogsCollection).doc();
    batch.set(logRef, {
      'productId': productId,
      'productName': productName,
      'action': action.value,
      'previousStock': previousStock,
      'newStock': newStock,
      'change': newStock - previousStock,
      if (reason != null) 'reason': reason,
      if (performedBy != null) 'performedBy': performedBy,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  /// Bulk adjust stock
  Future<void> bulkAdjustStock({
    required List<StockAdjustment> adjustments,
    String? performedBy,
  }) async {
    final batch = _db.batch();

    for (final adjustment in adjustments) {
      // Get current stock
      final productDoc = await _db
          .collection(AppConstants.productsCollection)
          .doc(adjustment.productId)
          .get();

      if (!productDoc.exists) continue;

      final productData = productDoc.data()!;
      final previousStock = productData['stock'] ?? 0;
      final productName = productData['name'] ?? '';
      final newStock = previousStock + adjustment.quantity;

      // Update product stock
      batch.update(productDoc.reference, {
        'stock': newStock,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Log the change
      final logRef =
          _db.collection(AppConstants.inventoryLogsCollection).doc();
      batch.set(logRef, {
        'productId': adjustment.productId,
        'productName': productName,
        'action': adjustment.action.value,
        'previousStock': previousStock,
        'newStock': newStock,
        'change': adjustment.quantity,
        if (adjustment.reason != null) 'reason': adjustment.reason,
        if (performedBy != null) 'performedBy': performedBy,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  /// Import stock from CSV data
  Future<ImportResult> importFromCSV(List<Map<String, dynamic>> rows) async {
    int success = 0;
    int failed = 0;
    final errors = <String>[];

    for (final row in rows) {
      try {
        final sku = row['sku']?.toString();
        final stock = int.tryParse(row['stock']?.toString() ?? '');

        if (sku == null || stock == null) {
          errors.add('Invalid row: missing sku or stock');
          failed++;
          continue;
        }

        // Find product by SKU
        final querySnapshot = await _db
            .collection(AppConstants.productsCollection)
            .where('sku', isEqualTo: sku)
            .limit(1)
            .get();

        if (querySnapshot.docs.isEmpty) {
          errors.add('Product not found: $sku');
          failed++;
          continue;
        }

        final productDoc = querySnapshot.docs.first;

        await adjustStock(
          productId: productDoc.id,
          newStock: stock,
          action: InventoryAction.import,
          reason: 'CSV Import',
        );

        success++;
      } catch (e) {
        errors.add('Error processing row: $e');
        failed++;
      }
    }

    return ImportResult(success: success, failed: failed, errors: errors);
  }

  /// Get low stock items count
  Future<int> getLowStockCount() async {
    final snapshot = await _db
        .collection(AppConstants.productsCollection)
        .where('stock', isLessThanOrEqualTo: AppConstants.lowStockThreshold)
        .where('stock', isGreaterThan: 0)
        .get();

    return snapshot.size;
  }

  /// Get out of stock items count
  Future<int> getOutOfStockCount() async {
    final snapshot = await _db
        .collection(AppConstants.productsCollection)
        .where('stock', isLessThanOrEqualTo: 0)
        .get();

    return snapshot.size;
  }
}

/// Inventory service provider
final inventoryServiceProvider = Provider<InventoryService>((ref) {
  return InventoryService();
});

/// Import result
class ImportResult {
  final int success;
  final int failed;
  final List<String> errors;

  const ImportResult({
    required this.success,
    required this.failed,
    required this.errors,
  });
}

/// Inventory stats provider
final inventoryStatsProvider = FutureProvider<InventoryStats>((ref) async {
  final snapshot =
      await _firestore.collection(AppConstants.productsCollection).get();

  int totalProducts = 0;
  int totalStock = 0;
  int lowStockCount = 0;
  int outOfStockCount = 0;
  double totalValue = 0;

  for (final doc in snapshot.docs) {
    final data = doc.data();
    final stock = data['stock'] ?? 0;
    final price = (data['basePrice'] ?? 0).toDouble();

    totalProducts++;
    totalStock += stock as int;
    totalValue += stock * price;

    if (stock <= 0) {
      outOfStockCount++;
    } else if (stock <= AppConstants.lowStockThreshold) {
      lowStockCount++;
    }
  }

  return InventoryStats(
    totalProducts: totalProducts,
    totalStock: totalStock,
    lowStockCount: lowStockCount,
    outOfStockCount: outOfStockCount,
    totalValue: totalValue,
  );
});

/// Inventory statistics
class InventoryStats {
  final int totalProducts;
  final int totalStock;
  final int lowStockCount;
  final int outOfStockCount;
  final double totalValue;

  const InventoryStats({
    required this.totalProducts,
    required this.totalStock,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalValue,
  });
}
