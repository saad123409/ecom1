/// Firestore Service - Database operations
library;

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_constants.dart';
import '../models/models.dart';

/// Firestore Service Provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

/// Firestore database service
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== PRODUCTS ====================

  /// Get products collection reference
  CollectionReference<Map<String, dynamic>> get _productsRef =>
      _firestore.collection(FirestoreCollections.products);

  /// Get all products with pagination
  Future<List<Product>> getProducts({
    String? categoryId,
    String? searchQuery,
    String? sortBy,
    bool descending = true,
    DocumentSnapshot? lastDocument,
    int limit = AppConstants.productsPerPage,
  }) async {
    Query<Map<String, dynamic>> query = _productsRef.where('isActive', isEqualTo: true);

    // Filter by category
    if (categoryId != null && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }

    // Sort
    switch (sortBy) {
      case 'price_low':
        query = query.orderBy('price', descending: false);
        break;
      case 'price_high':
        query = query.orderBy('price', descending: true);
        break;
      case 'newest':
        query = query.orderBy('createdAt', descending: true);
        break;
      case 'popularity':
        query = query.orderBy('reviewCount', descending: true);
        break;
      default:
        query = query.orderBy('createdAt', descending: true);
    }

    // Pagination
    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    query = query.limit(limit);

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
  }

  /// Get featured products
  Future<List<Product>> getFeaturedProducts({int limit = 10}) async {
    final snapshot = await _productsRef
        .where('isActive', isEqualTo: true)
        .where('featured', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
  }

  /// Get product by ID
  Future<Product?> getProductById(String productId) async {
    final doc = await _productsRef.doc(productId).get();
    if (!doc.exists) return null;
    return Product.fromFirestore(doc);
  }

  /// Search products
  Future<List<Product>> searchProducts(String query, {int limit = 20}) async {
    // Note: For production, use Algolia or ElasticSearch for better search
    // This is a basic implementation using Firestore
    final queryLower = query.toLowerCase();
    
    final snapshot = await _productsRef
        .where('isActive', isEqualTo: true)
        .orderBy('title')
        .limit(100)
        .get();

    return snapshot.docs
        .map((doc) => Product.fromFirestore(doc))
        .where((product) =>
            product.title.toLowerCase().contains(queryLower) ||
            product.description.toLowerCase().contains(queryLower) ||
            (product.tags?.any((tag) => tag.toLowerCase().contains(queryLower)) ?? false))
        .take(limit)
        .toList();
  }

  /// Get similar products
  Future<List<Product>> getSimilarProducts(
    String productId,
    String categoryId, {
    int limit = 8,
  }) async {
    final snapshot = await _productsRef
        .where('isActive', isEqualTo: true)
        .where('categoryId', isEqualTo: categoryId)
        .limit(limit + 1)
        .get();

    return snapshot.docs
        .map((doc) => Product.fromFirestore(doc))
        .where((p) => p.id != productId)
        .take(limit)
        .toList();
  }

  /// Stream product updates
  Stream<Product?> streamProduct(String productId) {
    return _productsRef.doc(productId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Product.fromFirestore(doc);
    });
  }

  /// Stream featured products for real-time updates
  Stream<List<Product>> streamFeaturedProducts({int limit = 10}) {
    return _productsRef
        .where('isActive', isEqualTo: true)
        .where('featured', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => 
            snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList());
  }

  /// Stream active products for home page (limited for fast load)
  Stream<List<Product>> streamAllProducts({int limit = 50}) {
    return _productsRef
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => 
            snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList());
  }

  /// Stream all active products for real-time updates
  Stream<List<Product>> streamProducts({String? categoryId, int limit = 50}) {
    Query<Map<String, dynamic>> query = _productsRef.where('isActive', isEqualTo: true);
    
    if (categoryId != null && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }
    
    return query
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => 
            snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList());
  }

  // ==================== CATEGORIES ====================

  /// Get categories collection reference
  CollectionReference<Map<String, dynamic>> get _categoriesRef =>
      _firestore.collection(FirestoreCollections.categories);

  /// Get all categories
  Future<List<Category>> getCategories() async {
    final snapshot = await _categoriesRef
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .get();

    return snapshot.docs.map((doc) => Category.fromFirestore(doc)).toList();
  }

  /// Stream categories for real-time updates
  Stream<List<Category>> streamCategories() {
    return _categoriesRef
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) => 
            snapshot.docs.map((doc) => Category.fromFirestore(doc)).toList());
  }

  /// Get category by ID
  Future<Category?> getCategoryById(String categoryId) async {
    final doc = await _categoriesRef.doc(categoryId).get();
    if (!doc.exists) return null;
    return Category.fromFirestore(doc);
  }

  // ==================== USERS ====================

  /// Get users collection reference
  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection(FirestoreCollections.users);

  /// Create or update user document
  Future<void> createOrUpdateUser(AppUser user) async {
    await _usersRef.doc(user.uid).set(
      user.toMap(),
      SetOptions(merge: true),
    );
  }

  /// Get user by ID
  Future<AppUser?> getUserById(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromFirestore(doc);
  }

  /// Stream user updates
  Stream<AppUser?> streamUser(String uid) {
    return _usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromFirestore(doc);
    });
  }

  /// Update user addresses
  Future<void> updateUserAddresses(String uid, List<Address> addresses) async {
    await _usersRef.doc(uid).update({
      'addresses': addresses.map((a) => a.toMap()).toList(),
    });
  }

  /// Update FCM token
  Future<void> updateFcmToken(String uid, String token) async {
    await _usersRef.doc(uid).update({'fcmToken': token});
  }

  // ==================== CART ====================

  /// Get carts collection reference
  CollectionReference<Map<String, dynamic>> get _cartsRef =>
      _firestore.collection(FirestoreCollections.carts);

  /// Get cart for user
  Future<Cart> getCart(String uid) async {
    final doc = await _cartsRef.doc(uid).get();
    if (!doc.exists) return Cart(uid: uid);
    return Cart.fromMap(doc.data()!, uid);
  }

  /// Save cart
  Future<void> saveCart(String uid, Cart cart) async {
    await _cartsRef.doc(uid).set(cart.toMap());
  }

  /// Clear cart
  Future<void> clearCart(String uid) async {
    await _cartsRef.doc(uid).delete();
  }

  /// Stream cart updates
  Stream<Cart> streamCart(String uid) {
    return _cartsRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return Cart(uid: uid);
      return Cart.fromMap(doc.data()!, uid);
    });
  }

  // ==================== ORDERS ====================

  /// Get orders collection reference
  CollectionReference<Map<String, dynamic>> get _ordersRef =>
      _firestore.collection(FirestoreCollections.orders);

  /// Get orders for user
  Future<List<Order>> getOrders(
    String uid, {
    int limit = AppConstants.ordersPerPage,
    DocumentSnapshot? lastDocument,
  }) async {
    Query<Map<String, dynamic>> query = _ordersRef
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    query = query.limit(limit);

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => Order.fromFirestore(doc)).toList();
  }

  /// Get order by ID
  Future<Order?> getOrderById(String orderId) async {
    final doc = await _ordersRef.doc(orderId).get();
    if (!doc.exists) return null;
    return Order.fromFirestore(doc);
  }

  /// Stream order updates
  Stream<Order?> streamOrder(String orderId) {
    return _ordersRef.doc(orderId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Order.fromFirestore(doc);
    });
  }

  /// Create order (note: actual order creation should be done via Cloud Functions)
  Future<String> createOrder(Order order) async {
    final docRef = await _ordersRef.add(order.toMap());
    return docRef.id;
  }

  // ==================== BANNERS ====================

  /// Get active banners
  Future<List<Banner>> getActiveBanners() async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.banners)
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .get();

    return snapshot.docs
        .map((doc) => Banner.fromFirestore(doc))
        .where((banner) => banner.isCurrentlyValid)
        .toList();
  }

  // ==================== COUPONS ====================

  /// Validate coupon
  Future<Coupon?> validateCoupon(String code) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.coupons)
        .where('code', isEqualTo: code.toUpperCase())
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final coupon = Coupon.fromFirestore(snapshot.docs.first);
    return coupon.isValid ? coupon : null;
  }

  // ==================== INVENTORY ====================

  /// Check product stock
  Future<int> checkStock(String productId) async {
    final doc = await _firestore
        .collection(FirestoreCollections.inventory)
        .doc(productId)
        .get();

    if (!doc.exists) return 0;

    final data = doc.data()!;
    final available = data['availableQty'] as int? ?? 0;
    final reserved = data['reservedQty'] as int? ?? 0;
    return available - reserved;
  }

  /// Check stock for multiple products
  Future<Map<String, int>> checkStockBatch(List<String> productIds) async {
    final result = <String, int>{};
    
    // Firestore allows max 10 items in whereIn
    for (var i = 0; i < productIds.length; i += 10) {
      final batch = productIds.skip(i).take(10).toList();
      final snapshot = await _firestore
          .collection(FirestoreCollections.inventory)
          .where(FieldPath.documentId, whereIn: batch)
          .get();

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final available = data['availableQty'] as int? ?? 0;
        final reserved = data['reservedQty'] as int? ?? 0;
        result[doc.id] = available - reserved;
      }
    }

    return result;
  }

  // ==================== ACCOUNT DELETION ====================

  /// Delete all user data (Required for Play Store compliance)
  Future<void> deleteUserData(String uid) async {
    final batch = _firestore.batch();

    // Delete user's cart
    final cartDoc = _firestore.collection(FirestoreCollections.carts).doc(uid);
    batch.delete(cartDoc);

    // Delete user document
    final userDoc = _firestore.collection(FirestoreCollections.users).doc(uid);
    batch.delete(userDoc);

    // Commit the batch delete
    await batch.commit();

    // Delete user's orders (in separate operation due to potential size)
    final ordersSnapshot = await _firestore
        .collection(FirestoreCollections.orders)
        .where('userId', isEqualTo: uid)
        .get();

    // Delete orders in batches of 500 (Firestore limit)
    for (var i = 0; i < ordersSnapshot.docs.length; i += 500) {
      final orderBatch = _firestore.batch();
      final chunk = ordersSnapshot.docs.skip(i).take(500);
      for (final doc in chunk) {
        orderBatch.delete(doc.reference);
      }
      await orderBatch.commit();
    }

    // Delete user's reviews
    final reviewsSnapshot = await _firestore
        .collection(FirestoreCollections.reviews)
        .where('userId', isEqualTo: uid)
        .get();

    for (var i = 0; i < reviewsSnapshot.docs.length; i += 500) {
      final reviewBatch = _firestore.batch();
      final chunk = reviewsSnapshot.docs.skip(i).take(500);
      for (final doc in chunk) {
        reviewBatch.delete(doc.reference);
      }
      await reviewBatch.commit();
    }
  }
}
