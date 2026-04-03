/// Products Feature Providers
library;

import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/constants.dart';
import '../models/admin_product.dart';

/// Firestore instance
final _firestore = FirebaseFirestore.instance;
// ignore: unused_element
final _storage = FirebaseStorage.instance;

/// Product filter state provider
final productFilterProvider = StateProvider<ProductFilter>((ref) {
  return const ProductFilter();
});

/// Products list provider with filtering
final productsProvider = StreamProvider<List<AdminProduct>>((ref) {
  final filter = ref.watch(productFilterProvider);

  Query<Map<String, dynamic>> query =
      _firestore.collection(AppConstants.productsCollection);

  // Apply filters
  if (filter.categoryId != null && filter.categoryId!.isNotEmpty) {
    query = query.where('categoryId', isEqualTo: filter.categoryId);
  }

  if (filter.isActive != null) {
    query = query.where('isActive', isEqualTo: filter.isActive);
  }

  if (filter.isFeatured != null) {
    query = query.where('isFeatured', isEqualTo: filter.isFeatured);
  }

  // Sort
  String sortField;
  switch (filter.sortBy) {
    case ProductSortOption.name:
      sortField = 'name';
    case ProductSortOption.basePrice:
      sortField = 'basePrice';
    case ProductSortOption.stock:
      sortField = 'stock';
    case ProductSortOption.createdAt:
      sortField = 'createdAt';
    case ProductSortOption.updatedAt:
      sortField = 'updatedAt';
  }
  query = query.orderBy(sortField, descending: filter.sortDescending);

  return query.snapshots().map((snapshot) {
    var products =
        snapshot.docs.map((doc) => AdminProduct.fromFirestore(doc)).toList();

    // Client-side filtering for complex queries
    if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
      final searchLower = filter.searchQuery!.toLowerCase();
      products = products
          .where((p) =>
              p.name.toLowerCase().contains(searchLower) ||
              p.description.toLowerCase().contains(searchLower) ||
              (p.sku?.toLowerCase().contains(searchLower) ?? false))
          .toList();
    }

    if (filter.isLowStock == true) {
      products = products.where((p) => p.isLowStock).toList();
    }

    if (filter.isOutOfStock == true) {
      products = products.where((p) => p.isOutOfStock).toList();
    }

    if (filter.minPrice != null) {
      products =
          products.where((p) => p.effectivePrice >= filter.minPrice!).toList();
    }

    if (filter.maxPrice != null) {
      products =
          products.where((p) => p.effectivePrice <= filter.maxPrice!).toList();
    }

    return products;
  });
});

/// Single product provider
final productProvider =
    StreamProvider.family<AdminProduct?, String>((ref, productId) {
  return _firestore
      .collection(AppConstants.productsCollection)
      .doc(productId)
      .snapshots()
      .map((doc) {
    if (!doc.exists) return null;
    return AdminProduct.fromFirestore(doc);
  });
});

/// Categories provider for dropdowns
final categoriesProvider = StreamProvider<List<CategoryOption>>((ref) {
  return _firestore
      .collection(AppConstants.categoriesCollection)
      .orderBy('name')
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return CategoryOption(
        id: doc.id,
        name: data['name'] ?? '',
        parentId: data['parentId'],
      );
    }).toList();
  });
});

/// Category option for dropdowns
class CategoryOption {
  final String id;
  final String name;
  final String? parentId;

  const CategoryOption({
    required this.id,
    required this.name,
    this.parentId,
  });
}

/// Products service for CRUD operations
class ProductsService {
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

  ProductsService({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  /// Create a new product
  Future<String> createProduct(AdminProduct product) async {
    final docRef = _db.collection(AppConstants.productsCollection).doc();
    final newProduct = product.copyWith(
      id: docRef.id,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await docRef.set(newProduct.toFirestore());
    return docRef.id;
  }

  /// Create a new product with specific ID (for when images are uploaded first)
  Future<void> createProductWithId(String productId, AdminProduct product) async {
    final docRef = _db.collection(AppConstants.productsCollection).doc(productId);
    final newProduct = product.copyWith(
      id: productId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await docRef.set(newProduct.toFirestore());
  }

  /// Update a product
  Future<void> updateProduct(AdminProduct product) async {
    final updatedProduct = product.copyWith(updatedAt: DateTime.now());
    await _db
        .collection(AppConstants.productsCollection)
        .doc(product.id)
        .update(updatedProduct.toFirestore());
  }

  /// Delete a product
  Future<void> deleteProduct(String productId) async {
    // Delete associated images from storage
    final product = await _db
        .collection(AppConstants.productsCollection)
        .doc(productId)
        .get();
    if (product.exists) {
      final data = product.data()!;
      final images = List<String>.from(data['images'] ?? []);
      final videos = List<String>.from(data['videos'] ?? []);

      // Delete media files
      for (final url in [...images, ...videos]) {
        try {
          await _storage.refFromURL(url).delete();
        } catch (_) {
          // Ignore errors for missing files
        }
      }
    }

    await _db
        .collection(AppConstants.productsCollection)
        .doc(productId)
        .delete();
  }

  /// Toggle product active status
  Future<void> toggleActive(String productId, bool isActive) async {
    await _db.collection(AppConstants.productsCollection).doc(productId).update({
      'isActive': isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Toggle product featured status
  Future<void> toggleFeatured(String productId, bool isFeatured) async {
    await _db.collection(AppConstants.productsCollection).doc(productId).update({
      'isFeatured': isFeatured,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update stock
  Future<void> updateStock(String productId, int newStock,
      {String? reason}) async {
    final batch = _db.batch();

    // Update product stock
    final productRef =
        _db.collection(AppConstants.productsCollection).doc(productId);
    batch.update(productRef, {
      'stock': newStock,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Log inventory change
    final logRef = _db.collection(AppConstants.inventoryLogsCollection).doc();
    batch.set(logRef, {
      'productId': productId,
      'newStock': newStock,
      'reason': reason ?? 'Manual adjustment',
      'timestamp': FieldValue.serverTimestamp(),
      'type': 'adjustment',
    });

    await batch.commit();
  }

  /// Upload image and return URL
  Future<String> uploadImage(
    String productId,
    Uint8List imageBytes,
    String fileName, {
    void Function(double)? onProgress,
  }) async {
    final ref = _storage.ref().child(
        '${AppConstants.productImagesPath}/$productId/${DateTime.now().millisecondsSinceEpoch}_$fileName');

    final uploadTask = ref.putData(
      imageBytes,
      SettableMetadata(contentType: 'image/${fileName.split('.').last}'),
    );

    if (onProgress != null) {
      uploadTask.snapshotEvents.listen((event) {
        final progress = event.bytesTransferred / event.totalBytes;
        onProgress(progress);
      });
    }

    await uploadTask;
    return await ref.getDownloadURL();
  }

  /// Upload video and return URL
  Future<String> uploadVideo(
    String productId,
    Uint8List videoBytes,
    String fileName, {
    void Function(double)? onProgress,
  }) async {
    final ref = _storage.ref().child(
        '${AppConstants.productVideosPath}/$productId/${DateTime.now().millisecondsSinceEpoch}_$fileName');

    final uploadTask = ref.putData(
      videoBytes,
      SettableMetadata(contentType: 'video/${fileName.split('.').last}'),
    );

    if (onProgress != null) {
      uploadTask.snapshotEvents.listen((event) {
        final progress = event.bytesTransferred / event.totalBytes;
        onProgress(progress);
      });
    }

    await uploadTask;
    return await ref.getDownloadURL();
  }

  /// Delete media file
  Future<void> deleteMedia(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {
      // Ignore errors for missing files
    }
  }

  /// Bulk update stock
  Future<void> bulkUpdateStock(Map<String, int> stockUpdates) async {
    final batch = _db.batch();

    for (final entry in stockUpdates.entries) {
      final productRef =
          _db.collection(AppConstants.productsCollection).doc(entry.key);
      batch.update(productRef, {
        'stock': entry.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  /// Bulk delete products
  Future<void> bulkDelete(List<String> productIds) async {
    for (final id in productIds) {
      await deleteProduct(id);
    }
  }
}

/// Products service provider
final productsServiceProvider = Provider<ProductsService>((ref) {
  return ProductsService();
});

/// Selected products for bulk operations
final selectedProductsProvider = StateProvider<Set<String>>((ref) {
  return {};
});

/// Product stats provider
final productStatsProvider = FutureProvider<ProductStats>((ref) async {
  final snapshot =
      await _firestore.collection(AppConstants.productsCollection).get();

  int total = 0;
  int active = 0;
  int lowStock = 0;
  int outOfStock = 0;
  int featured = 0;

  for (final doc in snapshot.docs) {
    final data = doc.data();
    total++;
    if (data['isActive'] == true) active++;
    if (data['isFeatured'] == true) featured++;

    final stock = data['stock'] ?? 0;
    if (stock <= 0) {
      outOfStock++;
    } else if (stock <= AppConstants.lowStockThreshold) {
      lowStock++;
    }
  }

  return ProductStats(
    total: total,
    active: active,
    lowStock: lowStock,
    outOfStock: outOfStock,
    featured: featured,
  );
});

/// Product statistics
class ProductStats {
  final int total;
  final int active;
  final int lowStock;
  final int outOfStock;
  final int featured;

  const ProductStats({
    required this.total,
    required this.active,
    required this.lowStock,
    required this.outOfStock,
    required this.featured,
  });
}
