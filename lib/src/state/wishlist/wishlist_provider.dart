/// Wishlist Provider - Wishlist state management
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/auth_provider.dart';
import '../cart/cart_provider.dart'; // For sharedPreferencesProvider

/// Key for local wishlist storage
const _localWishlistKey = 'local_wishlist';

/// Wishlist state - just a list of product IDs
class WishlistState {
  final List<String> productIds;
  final bool isLoading;

  const WishlistState({
    this.productIds = const [],
    this.isLoading = false,
  });

  WishlistState copyWith({
    List<String>? productIds,
    bool? isLoading,
  }) {
    return WishlistState(
      productIds: productIds ?? this.productIds,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  bool contains(String productId) => productIds.contains(productId);
  int get count => productIds.length;
  bool get isEmpty => productIds.isEmpty;
  bool get isNotEmpty => productIds.isNotEmpty;
}

/// Wishlist notifier
class WishlistNotifier extends StateNotifier<WishlistState> {
  final FirebaseFirestore _firestore;
  String? _userId;
  final SharedPreferences _prefs;

  WishlistNotifier(
    this._firestore,
    this._userId,
    this._prefs,
  ) : super(const WishlistState()) {
    _loadWishlistSync();
    _loadWishlist();
  }

  /// Load local wishlist synchronously
  void _loadWishlistSync() {
    final wishlistJson = _prefs.getString(_localWishlistKey);
    if (wishlistJson != null) {
      try {
        final ids = (jsonDecode(wishlistJson) as List).cast<String>();
        state = state.copyWith(productIds: ids);
      } catch (e) {
        // Ignore errors
      }
    }
  }

  /// Set user ID
  void setUserId(String userId) {
    _userId = userId;
    _loadWishlist();
  }

  /// Called when user logs in
  Future<void> onUserLogin(String userId) async {
    _userId = userId;
    
    // Merge local wishlist with Firestore
    if (state.isNotEmpty) {
      await _saveToFirestore();
    } else {
      await _loadWishlist();
    }
    
    // Clear local wishlist
    await _prefs.remove(_localWishlistKey);
  }

  /// Called when user logs out
  Future<void> onUserLogout() async {
    if (state.isNotEmpty) {
      await _saveLocalWishlist();
    }
    _userId = null;
  }

  /// Load wishlist from Firestore or local storage
  Future<void> _loadWishlist() async {
    state = state.copyWith(isLoading: true);
    
    if (_userId != null) {
      try {
        final doc = await _firestore
            .collection('users')
            .doc(_userId)
            .collection('wishlist')
            .doc('items')
            .get();
        
        if (doc.exists) {
          final data = doc.data();
          final ids = (data?['productIds'] as List?)?.cast<String>() ?? [];
          
          // Merge with local
          final localIds = state.productIds;
          final mergedIds = {...localIds, ...ids}.toList();
          state = state.copyWith(productIds: mergedIds, isLoading: false);
          
          if (localIds.isNotEmpty) {
            await _saveToFirestore();
          }
        } else {
          state = state.copyWith(isLoading: false);
        }
      } catch (e) {
        state = state.copyWith(isLoading: false);
      }
    } else {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Save to Firestore
  Future<void> _saveToFirestore() async {
    if (_userId == null) return;
    
    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('wishlist')
          .doc('items')
          .set({
        'productIds': state.productIds,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Ignore errors
    }
  }

  /// Save to local storage
  Future<void> _saveLocalWishlist() async {
    await _prefs.setString(_localWishlistKey, jsonEncode(state.productIds));
  }

  /// Toggle wishlist item
  Future<void> toggle(String productId) async {
    final currentIds = List<String>.from(state.productIds);
    
    if (currentIds.contains(productId)) {
      currentIds.remove(productId);
    } else {
      currentIds.add(productId);
    }
    
    state = state.copyWith(productIds: currentIds);
    
    if (_userId != null) {
      await _saveToFirestore();
    } else {
      await _saveLocalWishlist();
    }
  }

  /// Add to wishlist
  Future<void> add(String productId) async {
    if (state.contains(productId)) return;
    
    final currentIds = List<String>.from(state.productIds);
    currentIds.add(productId);
    state = state.copyWith(productIds: currentIds);
    
    if (_userId != null) {
      await _saveToFirestore();
    } else {
      await _saveLocalWishlist();
    }
  }

  /// Remove from wishlist
  Future<void> remove(String productId) async {
    if (!state.contains(productId)) return;
    
    final currentIds = List<String>.from(state.productIds);
    currentIds.remove(productId);
    state = state.copyWith(productIds: currentIds);
    
    if (_userId != null) {
      await _saveToFirestore();
    } else {
      await _saveLocalWishlist();
    }
  }

  /// Clear wishlist
  Future<void> clear() async {
    state = state.copyWith(productIds: []);
    
    if (_userId != null) {
      await _saveToFirestore();
    } else {
      await _prefs.remove(_localWishlistKey);
    }
  }
}

/// Wishlist provider
final wishlistProvider = StateNotifierProvider<WishlistNotifier, WishlistState>((ref) {
  final authState = ref.watch(authStateProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  
  return WishlistNotifier(
    FirebaseFirestore.instance,
    authState.maybeWhen(
      data: (user) => user?.uid,
      orElse: () => null,
    ),
    prefs,
  );
});

/// Check if product is in wishlist
final isInWishlistProvider = Provider.family<bool, String>((ref, productId) {
  final wishlist = ref.watch(wishlistProvider);
  return wishlist.contains(productId);
});

/// Wishlist count provider
final wishlistCountProvider = Provider<int>((ref) {
  final wishlist = ref.watch(wishlistProvider);
  return wishlist.count;
});
