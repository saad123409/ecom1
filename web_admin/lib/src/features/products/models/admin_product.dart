/// Admin Product Model with full CRUD support
library;

import 'package:cloud_firestore/cloud_firestore.dart';

/// Product model for admin operations
class AdminProduct {
  final String id;
  final String name;
  final String description;
  final String categoryId;
  final String? categoryName;
  final double basePrice;
  final double? salePrice;
  final double deliveryCharge;  // Delivery charge for this product
  final int stock;
  final List<String> images;
  final List<String> videos;
  final Map<String, dynamic> attributes;
  final List<ProductVariant> variants;
  final bool isActive;
  final bool isFeatured;
  final bool codAvailable;  // Cash on Delivery availability
  final bool returnEligible;  // Return policy: eligible for returns
  final int returnDays;  // Return window in days (e.g., 1, 2, 7)
  final String? sku;
  final double? weight;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AdminProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    this.categoryName,
    required this.basePrice,
    this.salePrice,
    this.deliveryCharge = 50.0,  // Default ₹50 delivery
    required this.stock,
    this.images = const [],
    this.videos = const [],
    this.attributes = const {},
    this.variants = const [],
    this.isActive = true,
    this.isFeatured = false,
    this.codAvailable = true,
    this.returnEligible = true,
    this.returnDays = 7,
    this.sku,
    this.weight,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create from Firestore document
  factory AdminProduct.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Safely parse attributes - handle both Map and List cases
    Map<String, dynamic> attributes = {};
    final rawAttributes = data['attributes'];
    if (rawAttributes is Map) {
      attributes = Map<String, dynamic>.from(rawAttributes);
    }
    
    // Safely parse variants - ensure it's a List of Maps
    List<ProductVariant> variants = [];
    final rawVariants = data['variants'];
    if (rawVariants is List) {
      for (var v in rawVariants) {
        if (v is Map<String, dynamic>) {
          variants.add(ProductVariant.fromMap(v));
        } else if (v is Map) {
          variants.add(ProductVariant.fromMap(Map<String, dynamic>.from(v)));
        }
      }
    }
    
    return AdminProduct(
      id: doc.id,
      name: data['name'] ?? data['title'] ?? '',
      description: data['description'] ?? '',
      categoryId: data['categoryId'] ?? '',
      categoryName: data['categoryName'],
      basePrice: (data['basePrice'] ?? data['mrp'] ?? data['price'] ?? 0).toDouble(),
      salePrice: data['salePrice']?.toDouble(),
      deliveryCharge: (data['deliveryCharge'] ?? 50.0).toDouble(),
      stock: data['stock'] ?? 0,
      images: _parseStringList(data['images']),
      videos: _parseStringList(data['videos']),
      attributes: attributes,
      variants: variants,
      isActive: data['isActive'] ?? true,
      isFeatured: data['isFeatured'] ?? data['featured'] ?? false,
      codAvailable: data['codAvailable'] ?? true,
      returnEligible: data['returnEligible'] ?? true,
      returnDays: data['returnDays'] ?? 7,
      sku: data['sku'],
      weight: data['weight']?.toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
  
  /// Helper to safely parse string lists
  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.whereType<String>().toList();
    }
    return [];
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'title': name,  // For compatibility with main app
      'description': description,
      'categoryId': categoryId,
      if (categoryName != null) 'categoryName': categoryName,
      'basePrice': basePrice,
      'price': salePrice ?? basePrice,  // Effective price for main app
      'mrp': basePrice,  // Original price as MRP
      if (salePrice != null) 'salePrice': salePrice,
      'deliveryCharge': deliveryCharge,
      'stock': stock,
      'images': images,
      'videos': videos,
      'videoUrl': videos.isNotEmpty ? videos.first : null,  // For main app compatibility
      'attributes': attributes,
      'variants': variants.map((v) => v.toMap()).toList(),
      'isActive': isActive,
      'isFeatured': isFeatured,
      'featured': isFeatured,  // For compatibility with main app
      'codAvailable': codAvailable,
      'returnEligible': returnEligible,
      'returnDays': returnDays,
      if (sku != null) 'sku': sku,
      if (weight != null) 'weight': weight,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Effective price (sale or base)
  double get effectivePrice => salePrice ?? basePrice;

  /// Check if on sale
  bool get isOnSale => salePrice != null && salePrice! < basePrice;

  /// Discount percentage
  int get discountPercentage {
    if (!isOnSale) return 0;
    return (((basePrice - salePrice!) / basePrice) * 100).round();
  }

  /// Check low stock
  bool get isLowStock => stock <= 5 && stock > 0;

  /// Check out of stock
  bool get isOutOfStock => stock <= 0;

  /// Copy with modifications
  AdminProduct copyWith({
    String? id,
    String? name,
    String? description,
    String? categoryId,
    String? categoryName,
    double? basePrice,
    double? salePrice,
    double? deliveryCharge,
    int? stock,
    List<String>? images,
    List<String>? videos,
    Map<String, dynamic>? attributes,
    List<ProductVariant>? variants,
    bool? isActive,
    bool? isFeatured,
    bool? codAvailable,
    bool? returnEligible,
    int? returnDays,
    String? sku,
    double? weight,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AdminProduct(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      basePrice: basePrice ?? this.basePrice,
      salePrice: salePrice ?? this.salePrice,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      stock: stock ?? this.stock,
      images: images ?? this.images,
      videos: videos ?? this.videos,
      attributes: attributes ?? this.attributes,
      variants: variants ?? this.variants,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      codAvailable: codAvailable ?? this.codAvailable,
      returnEligible: returnEligible ?? this.returnEligible,
      returnDays: returnDays ?? this.returnDays,
      sku: sku ?? this.sku,
      weight: weight ?? this.weight,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Product variant model
class ProductVariant {
  final String id;
  final String name;
  final String? sku;
  final double? priceModifier;
  final int stock;
  final Map<String, String> options;

  const ProductVariant({
    required this.id,
    required this.name,
    this.sku,
    this.priceModifier,
    required this.stock,
    this.options = const {},
  });

  factory ProductVariant.fromMap(Map<String, dynamic> map) {
    return ProductVariant(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      sku: map['sku'],
      priceModifier: map['priceModifier']?.toDouble(),
      stock: map['stock'] ?? 0,
      options: Map<String, String>.from(map['options'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      if (sku != null) 'sku': sku,
      if (priceModifier != null) 'priceModifier': priceModifier,
      'stock': stock,
      'options': options,
    };
  }

  ProductVariant copyWith({
    String? id,
    String? name,
    String? sku,
    double? priceModifier,
    int? stock,
    Map<String, String>? options,
  }) {
    return ProductVariant(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      priceModifier: priceModifier ?? this.priceModifier,
      stock: stock ?? this.stock,
      options: options ?? this.options,
    );
  }
}

/// Product filter options
class ProductFilter {
  final String? searchQuery;
  final String? categoryId;
  final bool? isActive;
  final bool? isFeatured;
  final bool? isLowStock;
  final bool? isOutOfStock;
  final double? minPrice;
  final double? maxPrice;
  final ProductSortOption sortBy;
  final bool sortDescending;

  const ProductFilter({
    this.searchQuery,
    this.categoryId,
    this.isActive,
    this.isFeatured,
    this.isLowStock,
    this.isOutOfStock,
    this.minPrice,
    this.maxPrice,
    this.sortBy = ProductSortOption.updatedAt,
    this.sortDescending = true,
  });

  ProductFilter copyWith({
    String? searchQuery,
    String? categoryId,
    bool? isActive,
    bool? isFeatured,
    bool? isLowStock,
    bool? isOutOfStock,
    double? minPrice,
    double? maxPrice,
    ProductSortOption? sortBy,
    bool? sortDescending,
  }) {
    return ProductFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      categoryId: categoryId ?? this.categoryId,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      isLowStock: isLowStock ?? this.isLowStock,
      isOutOfStock: isOutOfStock ?? this.isOutOfStock,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      sortBy: sortBy ?? this.sortBy,
      sortDescending: sortDescending ?? this.sortDescending,
    );
  }
}

/// Sort options for products
enum ProductSortOption {
  name,
  basePrice,
  stock,
  createdAt,
  updatedAt,
}
