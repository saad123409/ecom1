/// Products Provider - Product state management
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/models.dart';
import '../../services/services.dart';

/// Provider for all categories
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getCategories();
});

/// Provider for featured products
final featuredProductsProvider = FutureProvider<List<Product>>((ref) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getFeaturedProducts(limit: 20);
});

/// Provider for all products (for reels/play page)
final allProductsProvider = FutureProvider<List<Product>>((ref) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getProducts();
});

/// Provider for active banners
final bannersProvider = FutureProvider<List<Banner>>((ref) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getActiveBanners();
});

/// Product filter state
class ProductFilter {
  final String? categoryId;
  final String? searchQuery;
  final String sortBy;
  final double? minPrice;
  final double? maxPrice;

  const ProductFilter({
    this.categoryId,
    this.searchQuery,
    this.sortBy = 'newest',
    this.minPrice,
    this.maxPrice,
  });

  ProductFilter copyWith({
    String? categoryId,
    String? searchQuery,
    String? sortBy,
    double? minPrice,
    double? maxPrice,
  }) {
    return ProductFilter(
      categoryId: categoryId ?? this.categoryId,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
    );
  }
}

/// Provider for current product filter
final productFilterProvider = StateProvider<ProductFilter>((ref) {
  return const ProductFilter();
});

/// Provider for filtered products list
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  final filter = ref.watch(productFilterProvider);

  if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
    return firestoreService.searchProducts(filter.searchQuery!);
  }

  return firestoreService.getProducts(
    categoryId: filter.categoryId,
    sortBy: filter.sortBy,
  );
});

/// Provider for products by category
final productsByCategoryProvider =
    FutureProvider.family<List<Product>, String>((ref, categoryId) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getProducts(categoryId: categoryId);
});

/// Provider for single product details
final productDetailProvider =
    FutureProvider.family<Product?, String>((ref, productId) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getProductById(productId);
});

/// Stream provider for product updates
final productStreamProvider =
    StreamProvider.family<Product?, String>((ref, productId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamProduct(productId);
});

/// Stream provider for real-time categories (auto-updates when admin changes categories)
final categoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamCategories();
});

/// Stream provider for real-time featured products (auto-updates when admin changes products)
final featuredProductsStreamProvider = StreamProvider<List<Product>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamFeaturedProducts(limit: 20);
});

/// Stream provider for ALL active products (for home page - no limit)
final allProductsStreamProvider = StreamProvider<List<Product>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamAllProducts();
});

/// Stream provider for real-time products by category
final productsStreamProvider =
    StreamProvider.family<List<Product>, String?>((ref, categoryId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamProducts(categoryId: categoryId);
});

/// Provider for similar products
final similarProductsProvider =
    FutureProvider.family<List<Product>, ({String productId, String categoryId})>(
        (ref, params) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getSimilarProducts(
    params.productId,
    params.categoryId,
  );
});

/// Provider for search suggestions
final searchSuggestionsProvider =
    FutureProvider.family<List<Product>, String>((ref, query) async {
  if (query.length < 2) return [];
  
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.searchProducts(query, limit: 5);
});

/// Product stock check provider
final productStockProvider =
    FutureProvider.family<int, String>((ref, productId) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.checkStock(productId);
});

/// Notifier for managing product-related operations
class ProductsNotifier extends StateNotifier<AsyncValue<List<Product>>> {
  final FirestoreService _firestoreService;
  final ProductFilter _filter;

  ProductsNotifier(this._firestoreService, this._filter)
      : super(const AsyncValue.loading()) {
    loadProducts();
  }

  /// Load products based on current filter
  Future<void> loadProducts() async {
    state = const AsyncValue.loading();
    try {
      List<Product> products;

      if (_filter.searchQuery != null && _filter.searchQuery!.isNotEmpty) {
        products = await _firestoreService.searchProducts(_filter.searchQuery!);
      } else {
        products = await _firestoreService.getProducts(
          categoryId: _filter.categoryId,
          sortBy: _filter.sortBy,
        );
      }

      // Apply client-side price filter if needed
      if (_filter.minPrice != null || _filter.maxPrice != null) {
        products = products.where((p) {
          if (_filter.minPrice != null && p.price < _filter.minPrice!) {
            return false;
          }
          if (_filter.maxPrice != null && p.price > _filter.maxPrice!) {
            return false;
          }
          return true;
        }).toList();
      }

      state = AsyncValue.data(products);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Load more products for pagination
  Future<void> loadMore() async {
    final currentProducts = state.valueOrNull ?? [];
    if (currentProducts.isEmpty) return;

    try {
      final moreProducts = await _firestoreService.getProducts(
        categoryId: _filter.categoryId,
        sortBy: _filter.sortBy,
        // TODO: Pass lastDocument for proper pagination
      );

      state = AsyncValue.data([...currentProducts, ...moreProducts]);
    } catch (e, st) {
      // Keep existing products on error
      state = AsyncValue.error(e, st);
    }
  }

  /// Refresh products
  Future<void> refresh() async {
    await loadProducts();
  }
}
