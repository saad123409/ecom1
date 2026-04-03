/// Cart Provider - Shopping cart state management
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/models.dart';
import '../../services/services.dart';
import '../auth/auth_provider.dart';

/// Key for local cart storage
const _localCartKey = 'local_cart';

/// Cart state notifier
class CartNotifier extends StateNotifier<Cart> {
  final FirestoreService _firestoreService;
  String? _userId;
  final SharedPreferences _prefs;

  CartNotifier(
    this._firestoreService,
    this._userId,
    this._prefs,
  ) : super(const Cart()) {
    print('🛒 CartNotifier created with userId: $_userId');
    // IMPORTANT: Load local cart SYNCHRONOUSLY first to avoid empty state flash
    _loadLocalCartSync();
    print('🛒 After local sync, cart items: ${state.items.length}');
    // Then load/merge with Firestore asynchronously
    _loadCart();
  }
  
  /// Load local cart synchronously (called from constructor)
  void _loadLocalCartSync() {
    final cartJson = _prefs.getString(_localCartKey);
    print('🛒 Local cart JSON: ${cartJson != null ? "found" : "null"}');
    if (cartJson != null) {
      try {
        final cartMap = jsonDecode(cartJson) as Map<String, dynamic>;
        state = Cart.fromMap(cartMap);
        print('🛒 Loaded ${state.items.length} items from local storage');
      } catch (e) {
        print('🛒 Error loading local cart: $e');
        // Ignore errors, keep empty cart
      }
    }
  }

  /// Set user ID (called when initializing with existing logged in user)
  void setUserId(String userId) {
    _userId = userId;
    _loadCart();
  }

  /// Called when user logs in - save current cart to Firestore
  Future<void> onUserLogin(String userId) async {
    _userId = userId;
    
    // Save current cart items to Firestore (preserve cart across login)
    if (state.isNotEmpty) {
      state = state.copyWith(uid: userId);
      await _saveToFirestore();
    } else {
      // If cart is empty, try to load from Firestore
      final firestoreCart = await _firestoreService.getCart(userId);
      if (firestoreCart.isNotEmpty) {
        state = firestoreCart;
      }
    }
    
    // Clear local cart
    await _prefs.remove(_localCartKey);
  }

  /// Called when user logs out - keep cart in local storage
  Future<void> onUserLogout() async {
    // Save current cart to local storage before clearing user
    if (state.isNotEmpty) {
      await _saveLocalCart();
    }
    _userId = null;
    state = state.copyWith(uid: null);
  }

  /// Load cart from Firestore or local storage
  Future<void> _loadCart() async {
    print('🛒 _loadCart called, userId: $_userId');
    if (_userId != null) {
      // User is logged in - load from Firestore
      print('🛒 Loading from Firestore for user: $_userId');
      var cart = await _firestoreService.getCart(_userId!);
      print('🛒 Firestore cart has ${cart.items.length} items');
      
      // Check for local cart items to merge
      final localCartJson = _prefs.getString(_localCartKey);
      print('🛒 Local cart for merge: ${localCartJson != null ? "found" : "null"}');
      if (localCartJson != null) {
        try {
          final localCartMap = jsonDecode(localCartJson) as Map<String, dynamic>;
          final localCart = Cart.fromMap(localCartMap);
          
          if (localCart.isNotEmpty) {
            print('🛒 Merging ${localCart.items.length} local items');
            // Merge local items into Firestore cart
            for (final item in localCart.items) {
              cart = cart.addItem(item);
            }
            
            // Save merged cart to Firestore
            await _firestoreService.saveCart(_userId!, cart.copyWith(uid: _userId));
            
            // Clear local cart after successful merge
            await _prefs.remove(_localCartKey);
          }
        } catch (e) {
          print('🛒 Merge error: $e');
          // Ignore merge errors
        }
      }
      
      // IMPORTANT: If Firestore cart is empty but we already have items in state
      // (loaded synchronously from local storage), preserve those items
      print('🛒 Cart empty: ${cart.isEmpty}, state items: ${state.items.length}');
      if (cart.isEmpty && state.isNotEmpty) {
        print('🛒 Preserving ${state.items.length} items from state');
        // Save current state to Firestore
        await _firestoreService.saveCart(_userId!, state.copyWith(uid: _userId));
        state = state.copyWith(uid: _userId);
      } else {
        print('🛒 Setting state to cart with ${cart.items.length} items');
        state = cart;
      }
    } else {
      // User is not logged in, load from local storage
      print('🛒 No user, loading from local storage');
      _loadLocalCart();
    }
  }

  /// Load cart from local storage
  void _loadLocalCart() {
    final cartJson = _prefs.getString(_localCartKey);
    if (cartJson != null) {
      try {
        final cartMap = jsonDecode(cartJson) as Map<String, dynamic>;
        state = Cart.fromMap(cartMap);
      } catch (e) {
        state = const Cart();
      }
    }
  }

  /// Save cart to local storage
  Future<void> _saveLocalCart() async {
    final jsonMap = {
      'items': state.items.map((item) => item.toJsonMap()).toList(),
      'uid': state.uid,
    };
    await _prefs.setString(_localCartKey, jsonEncode(jsonMap));
  }

  /// Save cart to Firestore
  Future<void> _saveToFirestore() async {
    if (_userId != null) {
      print('🛒 Saving to Firestore: ${state.items.length} items');
      await _firestoreService.saveCart(_userId!, state.copyWith(uid: _userId));
    }
  }

  /// Add item to cart
  Future<void> addItem(CartItem item) async {
    print('🛒 addItem called: ${item.title}');
    state = state.addItem(item);
    print('🛒 Cart now has ${state.items.length} items');
    
    // ALWAYS save to local storage as backup
    await _saveLocalCart();
    print('🛒 Saved to local storage');
    
    if (_userId != null) {
      await _saveToFirestore();
    }
  }

  /// Add product to cart
  Future<void> addProduct(Product product, {int quantity = 1, ProductVariant? variant}) async {
    final item = CartItem.fromProduct(product, quantity: quantity, variant: variant);
    await addItem(item);
  }

  /// Remove item from cart
  Future<void> removeItem(String itemId) async {
    state = state.removeItem(itemId);
    
    // ALWAYS save to local storage as backup
    await _saveLocalCart();
    
    if (_userId != null) {
      await _saveToFirestore();
    }
  }

  /// Update item quantity
  Future<void> updateQuantity(String itemId, int quantity) async {
    state = state.updateItemQuantity(itemId, quantity);
    
    // ALWAYS save to local storage as backup
    await _saveLocalCart();
    
    if (_userId != null) {
      await _saveToFirestore();
    }
  }

  /// Increment item quantity
  Future<void> incrementQuantity(String itemId) async {
    final item = state.getItem(itemId);
    if (item != null) {
      await updateQuantity(itemId, item.quantity + 1);
    }
  }

  /// Decrement item quantity
  Future<void> decrementQuantity(String itemId) async {
    final item = state.getItem(itemId);
    if (item != null && item.quantity > 1) {
      await updateQuantity(itemId, item.quantity - 1);
    } else if (item != null) {
      await removeItem(itemId);
    }
  }

  /// Clear cart
  Future<void> clearCart() async {
    state = Cart(uid: _userId);
    
    // Clear both local and Firestore
    await _prefs.remove(_localCartKey);
    
    if (_userId != null) {
      await _firestoreService.clearCart(_userId!);
    }
  }

  /// Check if product is in cart
  bool containsProduct(String productId) {
    return state.containsProduct(productId);
  }

  /// Get item for product
  CartItem? getItemForProduct(String productId) {
    try {
      return state.items.firstWhere((item) => item.productId == productId);
    } catch (_) {
      return null;
    }
  }
}

/// Provider for shared preferences
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize sharedPreferencesProvider in main.dart');
});

/// Cart provider - keeps cart items even when user logs in
final cartProvider = StateNotifierProvider<CartNotifier, Cart>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  final prefs = ref.watch(sharedPreferencesProvider);

  // Check if user is already logged in FIRST before creating notifier
  final userId = ref.read(currentUserIdProvider);
  
  // Create notifier with userId if logged in (loads from Firestore + merges local)
  // Or without userId (loads from local storage only)
  final notifier = CartNotifier(firestoreService, userId, prefs);
  
  // Listen to user changes and sync cart accordingly
  ref.listen<String?>(currentUserIdProvider, (previous, next) {
    if (next != null && previous == null) {
      // User just logged in - save current cart to Firestore
      notifier.onUserLogin(next);
    } else if (next == null && previous != null) {
      // User logged out - load local cart
      notifier.onUserLogout();
    }
  });

  return notifier;
});

/// Provider for cart item count
final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.itemCount;
});

/// Provider for cart subtotal
final cartSubtotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.subtotal;
});

/// Provider for checking if a product is in cart
final isProductInCartProvider = Provider.family<bool, String>((ref, productId) {
  final cart = ref.watch(cartProvider);
  return cart.containsProduct(productId);
});

/// Coupon state
class CouponState {
  final Coupon? coupon;
  final bool isLoading;
  final String? error;
  final double discount;

  const CouponState({
    this.coupon,
    this.isLoading = false,
    this.error,
    this.discount = 0,
  });

  CouponState copyWith({
    Coupon? coupon,
    bool? isLoading,
    String? error,
    double? discount,
  }) {
    return CouponState(
      coupon: coupon ?? this.coupon,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      discount: discount ?? this.discount,
    );
  }
}

/// Coupon notifier
class CouponNotifier extends StateNotifier<CouponState> {
  final FirestoreService _firestoreService;

  CouponNotifier(this._firestoreService) : super(const CouponState());

  /// Apply coupon code
  Future<bool> applyCoupon(String code, double orderAmount) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final coupon = await _firestoreService.validateCoupon(code);

      if (coupon == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Invalid coupon code',
        );
        return false;
      }

      if (coupon.minOrderAmount != null && orderAmount < coupon.minOrderAmount!) {
        state = state.copyWith(
          isLoading: false,
          error: 'Minimum order amount is ₹${coupon.minOrderAmount!.toStringAsFixed(0)}',
        );
        return false;
      }

      final discount = coupon.calculateDiscount(orderAmount);

      state = CouponState(
        coupon: coupon,
        discount: discount,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to validate coupon',
      );
      return false;
    }
  }

  /// Remove applied coupon
  void removeCoupon() {
    state = const CouponState();
  }

  /// Recalculate discount for new order amount
  void recalculateDiscount(double orderAmount) {
    if (state.coupon != null) {
      final discount = state.coupon!.calculateDiscount(orderAmount);
      state = state.copyWith(discount: discount);
    }
  }
}

/// Coupon provider
final couponProvider = StateNotifierProvider<CouponNotifier, CouponState>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return CouponNotifier(firestoreService);
});
