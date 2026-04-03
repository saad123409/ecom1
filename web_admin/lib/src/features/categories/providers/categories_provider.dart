/// Categories Feature Providers
library;

import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/constants.dart';
import '../models/admin_category.dart';

final _firestore = FirebaseFirestore.instance;

/// All categories stream provider
final adminCategoriesProvider = StreamProvider<List<AdminCategory>>((ref) {
  return _firestore
      .collection(AppConstants.categoriesCollection)
      .orderBy('sortOrder')
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) => AdminCategory.fromFirestore(doc)).toList();
  });
});

/// Parent categories only
final parentCategoriesProvider = Provider<AsyncValue<List<AdminCategory>>>((ref) {
  final all = ref.watch(adminCategoriesProvider);
  return all.whenData((cats) => cats.where((c) => c.isParent).toList());
});

/// Subcategories for a parent
final subcategoriesProvider =
    Provider.family<List<AdminCategory>, String>((ref, parentId) {
  final all = ref.watch(adminCategoriesProvider);
  return all.maybeWhen(
    data: (cats) =>
        cats.where((c) => c.parentId == parentId).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
    orElse: () => [],
  );
});

/// Category stats
final categoryStatsProvider = Provider<AsyncValue<CategoryStats>>((ref) {
  final all = ref.watch(adminCategoriesProvider);
  return all.whenData((cats) {
    final parents = cats.where((c) => c.isParent && !c.isSpecial).length;
    final subs = cats.where((c) => !c.isParent && !c.isSpecial).length;
    final special = cats.where((c) => c.isSpecial).length;
    final active = cats.where((c) => c.isActive).length;
    final inactive = cats.where((c) => !c.isActive).length;
    return CategoryStats(
      total: cats.length,
      parents: parents,
      subcategories: subs,
      special: special,
      active: active,
      inactive: inactive,
    );
  });
});

class CategoryStats {
  final int total;
  final int parents;
  final int subcategories;
  final int special;
  final int active;
  final int inactive;

  const CategoryStats({
    required this.total,
    required this.parents,
    required this.subcategories,
    required this.special,
    required this.active,
    required this.inactive,
  });
}

/// Search filter for categories
final categorySearchProvider = StateProvider<String>((ref) => '');

/// Expanded parents in tree view
final expandedCategoriesProvider = StateProvider<Set<String>>((ref) => {});

/// Categories CRUD service
class CategoriesService {
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

  CategoriesService({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _db.collection(AppConstants.categoriesCollection);

  /// Create category
  Future<String> create(AdminCategory category) async {
    final docRef = _ref.doc();
    final data = category.copyWith(sortOrder: category.sortOrder).toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    await docRef.set(data);
    return docRef.id;
  }

  /// Update category
  Future<void> update(String id, Map<String, dynamic> data) async {
    await _ref.doc(id).update(data);
  }

  /// Delete category (and its subcategories)
  Future<void> delete(String id) async {
    final batch = _db.batch();

    // Delete subcategories
    final subs = await _ref.where('parentId', isEqualTo: id).get();
    for (final doc in subs.docs) {
      // Delete sub-subcategory images if any
      final subData = doc.data();
      if (subData['imageUrl'] != null &&
          (subData['imageUrl'] as String).isNotEmpty) {
        try {
          await _storage.refFromURL(subData['imageUrl']).delete();
        } catch (_) {}
      }
      batch.delete(doc.reference);
    }

    // Delete the category image
    final catDoc = await _ref.doc(id).get();
    if (catDoc.exists) {
      final catData = catDoc.data()!;
      if (catData['imageUrl'] != null &&
          (catData['imageUrl'] as String).isNotEmpty) {
        try {
          await _storage.refFromURL(catData['imageUrl']).delete();
        } catch (_) {}
      }
    }

    batch.delete(_ref.doc(id));
    await batch.commit();
  }

  /// Toggle active status
  Future<void> toggleActive(String id, bool isActive) async {
    await _ref.doc(id).update({'isActive': isActive});
  }

  /// Update sort order
  Future<void> reorder(List<String> orderedIds) async {
    final batch = _db.batch();
    for (int i = 0; i < orderedIds.length; i++) {
      batch.update(_ref.doc(orderedIds[i]), {'sortOrder': i});
    }
    await batch.commit();
  }

  /// Upload category image
  Future<String> uploadImage(
    String categoryId,
    Uint8List imageBytes,
    String fileName,
  ) async {
    final ref = _storage.ref().child(
        'categories/$categoryId/${DateTime.now().millisecondsSinceEpoch}_$fileName');
    await ref.putData(
      imageBytes,
      SettableMetadata(contentType: 'image/${fileName.split('.').last}'),
    );
    return await ref.getDownloadURL();
  }

  /// Get next sort order for a parent (or root)
  Future<int> getNextSortOrder({String? parentId}) async {
    Query<Map<String, dynamic>> query = _ref;
    if (parentId != null) {
      query = query.where('parentId', isEqualTo: parentId);
    } else {
      query = query.where('parentId', isEqualTo: null);
    }
    final snap = await query.orderBy('sortOrder', descending: true).limit(1).get();
    if (snap.docs.isEmpty) return 0;
    return (snap.docs.first.data()['sortOrder'] as int? ?? 0) + 1;
  }
}

/// Categories service provider
final categoriesServiceProvider = Provider<CategoriesService>((ref) {
  return CategoriesService();
});
