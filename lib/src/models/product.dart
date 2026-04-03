/// Product Model - Represents a product in the store
library;

import 'package:cloud_firestore/cloud_firestore.dart';

/// Product variant for different options (size, color, etc.)
class ProductVariant {
  final String id;
  final String name;
  final String? value;
  final double? priceModifier;
  final int stock;
  final String? sku;

  const ProductVariant({
    required this.id,
    required this.name,
    this.value,
    this.priceModifier,
    this.stock = 0,
    this.sku,
  });

  factory ProductVariant.fromMap(Map<String, dynamic> map) {
    return ProductVariant(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      value: map['value'] as String?,
      priceModifier: (map['priceModifier'] as num?)?.toDouble(),
      stock: map['stock'] as int? ?? 0,
      sku: map['sku'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'value': value,
      'priceModifier': priceModifier,
      'stock': stock,
      'sku': sku,
    };
  }

  ProductVariant copyWith({
    String? id,
    String? name,
    String? value,
    double? priceModifier,
    int? stock,
    String? sku,
  }) {
    return ProductVariant(
      id: id ?? this.id,
      name: name ?? this.name,
      value: value ?? this.value,
      priceModifier: priceModifier ?? this.priceModifier,
      stock: stock ?? this.stock,
      sku: sku ?? this.sku,
    );
  }

  /// Get the price for this variant (priceModifier acts as absolute price if set)
  double? get price => priceModifier;
}

/// Product attributes for specifications
class ProductAttribute {
  final String name;
  final String value;

  const ProductAttribute({
    required this.name,
    required this.value,
  });

  factory ProductAttribute.fromMap(Map<String, dynamic> map) {
    return ProductAttribute(
      name: map['name'] as String? ?? '',
      value: map['value'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'value': value,
    };
  }
}

/// Main Product model
class Product {
  final String id;
  final String title;
  final String description;
  final String categoryId;
  final double price;
  final double? mrp;
  final List<String> images;
  final String? videoUrl;
  final List<ProductVariant> variants;
  final int stock;
  final String? sku;
  final List<ProductAttribute> attributes;
  final bool featured;
  final bool isActive;
  final bool codAvailable;  // Cash on Delivery availability
  final bool returnEligible;  // Return policy eligibility
  final int returnDays;  // Return window in days
  final double? rating;
  final int reviewCount;
  final String? sellerName;
  final String? sellerInfo;
  final List<String>? tags;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.price,
    this.mrp,
    required this.images,
    this.videoUrl,
    this.variants = const [],
    this.stock = 0,
    this.sku,
    this.attributes = const [],
    this.featured = false,
    this.isActive = true,
    this.codAvailable = true,  // Default to true for all products
    this.returnEligible = true,  // Default to true
    this.returnDays = 7,  // Default 7 days
    this.rating,
    this.reviewCount = 0,
    this.sellerName,
    this.sellerInfo,
    this.tags,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create Product from Firestore document
  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product.fromMap(data, doc.id);
  }

  /// Create Product from Map with optional ID override
  factory Product.fromMap(Map<String, dynamic> map, [String? id]) {
    // Parse attributes - can be Map (from admin) or List
    List<ProductAttribute> attributes = [];
    final rawAttributes = map['attributes'];
    if (rawAttributes is List) {
      for (var a in rawAttributes) {
        if (a is Map<String, dynamic>) {
          attributes.add(ProductAttribute.fromMap(a));
        } else if (a is Map) {
          attributes.add(ProductAttribute.fromMap(Map<String, dynamic>.from(a)));
        }
      }
    } else if (rawAttributes is Map) {
      // Convert Map to List of attributes
      rawAttributes.forEach((key, value) {
        attributes.add(ProductAttribute(name: key.toString(), value: value.toString()));
      });
    }
    
    // Parse variants safely
    List<ProductVariant> variants = [];
    final rawVariants = map['variants'];
    if (rawVariants is List) {
      for (var v in rawVariants) {
        if (v is Map<String, dynamic>) {
          variants.add(ProductVariant.fromMap(v));
        } else if (v is Map) {
          variants.add(ProductVariant.fromMap(Map<String, dynamic>.from(v)));
        }
      }
    }
    
    // Parse images safely
    List<String> images = [];
    final rawImages = map['images'];
    if (rawImages is List) {
      images = rawImages.whereType<String>().toList();
    }
    
    return Product(
      id: id ?? map['id'] as String? ?? '',
      title: map['title'] as String? ?? map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? (map['basePrice'] as num?)?.toDouble() ?? 0.0,
      mrp: (map['mrp'] as num?)?.toDouble() ?? (map['basePrice'] as num?)?.toDouble(),
      images: images,
      videoUrl: map['videoUrl'] as String? ?? 
          ((map['videos'] is List && (map['videos'] as List).isNotEmpty) 
              ? (map['videos'] as List).first as String? 
              : null),
      variants: variants,
      stock: map['stock'] as int? ?? 0,
      sku: map['sku'] as String?,
      attributes: attributes,
      featured: map['featured'] as bool? ?? map['isFeatured'] as bool? ?? false,
      isActive: map['isActive'] as bool? ?? true,
      codAvailable: map['codAvailable'] as bool? ?? true,
      returnEligible: map['returnEligible'] as bool? ?? true,
      returnDays: map['returnDays'] as int? ?? 7,
      rating: (map['rating'] as num?)?.toDouble(),
      reviewCount: map['reviewCount'] as int? ?? 0,
      sellerName: map['sellerName'] as String?,
      sellerInfo: map['sellerInfo'] as String?,
      tags: (map['tags'] as List?)?.cast<String>(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert Product to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'price': price,
      'mrp': mrp,
      'images': images,
      'videoUrl': videoUrl,
      'variants': variants.map((v) => v.toMap()).toList(),
      'stock': stock,
      'sku': sku,
      'attributes': attributes.map((a) => a.toMap()).toList(),
      'featured': featured,
      'isActive': isActive,
      'codAvailable': codAvailable,
      'returnEligible': returnEligible,
      'returnDays': returnDays,
      'rating': rating,
      'reviewCount': reviewCount,
      'sellerName': sellerName,
      'sellerInfo': sellerInfo,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  /// Calculate discount percentage
  int? get discountPercentage {
    if (mrp == null || mrp! <= price) return null;
    return (((mrp! - price) / mrp!) * 100).round();
  }

  /// Get effective price (sale price if available, otherwise regular price)
  double get effectivePrice => price;

  /// Get the name (alias for title for compatibility)
  String get name => title;

  /// Check if product is in stock
  bool get isInStock => stock > 0;

  /// Get primary image
  String? get primaryImage => images.isNotEmpty ? images.first : null;

  /// Check if product has video
  bool get hasVideo => videoUrl != null && videoUrl!.isNotEmpty;

  /// Copy with method for immutable updates
  Product copyWith({
    String? id,
    String? title,
    String? description,
    String? categoryId,
    double? price,
    double? mrp,
    List<String>? images,
    String? videoUrl,
    List<ProductVariant>? variants,
    int? stock,
    String? sku,
    List<ProductAttribute>? attributes,
    bool? featured,
    bool? isActive,
    bool? codAvailable,
    bool? returnEligible,
    int? returnDays,
    double? rating,
    int? reviewCount,
    String? sellerName,
    String? sellerInfo,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      price: price ?? this.price,
      mrp: mrp ?? this.mrp,
      images: images ?? this.images,
      videoUrl: videoUrl ?? this.videoUrl,
      variants: variants ?? this.variants,
      stock: stock ?? this.stock,
      sku: sku ?? this.sku,
      attributes: attributes ?? this.attributes,
      featured: featured ?? this.featured,
      isActive: isActive ?? this.isActive,
      codAvailable: codAvailable ?? this.codAvailable,
      returnEligible: returnEligible ?? this.returnEligible,
      returnDays: returnDays ?? this.returnDays,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      sellerName: sellerName ?? this.sellerName,
      sellerInfo: sellerInfo ?? this.sellerInfo,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Product(id: $id, title: $title, price: $price)';
}
