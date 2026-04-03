/// Category Model - Represents a product category
library;

import 'package:cloud_firestore/cloud_firestore.dart';

/// Main Category model
class Category {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? imageUrl;
  final String? parentId;
  final int sortOrder;
  final bool isActive;
  final int productCount;
  final DateTime createdAt;

  const Category({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.imageUrl,
    this.parentId,
    this.sortOrder = 0,
    this.isActive = true,
    this.productCount = 0,
    required this.createdAt,
  });

  /// Create Category from Firestore document
  factory Category.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Category.fromMap(data, doc.id);
  }

  /// Create Category from Map
  factory Category.fromMap(Map<String, dynamic> map, [String? id]) {
    return Category(
      id: id ?? map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      slug: map['slug'] as String? ?? '',
      description: map['description'] as String?,
      imageUrl: map['imageUrl'] as String?,
      parentId: map['parentId'] as String?,
      sortOrder: map['sortOrder'] as int? ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      productCount: map['productCount'] as int? ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert Category to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'imageUrl': imageUrl,
      'parentId': parentId,
      'sortOrder': sortOrder,
      'isActive': isActive,
      'productCount': productCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Check if this is a parent category
  bool get isParentCategory => parentId == null || parentId!.isEmpty;

  Category copyWith({
    String? id,
    String? name,
    String? slug,
    String? description,
    String? imageUrl,
    String? parentId,
    int? sortOrder,
    bool? isActive,
    int? productCount,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      parentId: parentId ?? this.parentId,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      productCount: productCount ?? this.productCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Category(id: $id, name: $name, slug: $slug)';
}

/// Banner model for home page promotions
class Banner {
  final String id;
  final String title;
  final String? subtitle;
  final String imageUrl;
  final String? linkType; // product, category, url, none
  final String? linkValue; // productId, categoryId, or url
  final int sortOrder;
  final bool isActive;
  final DateTime? startDate;
  final DateTime? endDate;

  const Banner({
    required this.id,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.linkType,
    this.linkValue,
    this.sortOrder = 0,
    this.isActive = true,
    this.startDate,
    this.endDate,
  });

  factory Banner.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Banner.fromMap(data, doc.id);
  }

  factory Banner.fromMap(Map<String, dynamic> map, [String? id]) {
    return Banner(
      id: id ?? map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      subtitle: map['subtitle'] as String?,
      imageUrl: map['imageUrl'] as String? ?? '',
      linkType: map['linkType'] as String?,
      linkValue: map['linkValue'] as String?,
      sortOrder: map['sortOrder'] as int? ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      startDate: (map['startDate'] as Timestamp?)?.toDate(),
      endDate: (map['endDate'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'linkType': linkType,
      'linkValue': linkValue,
      'sortOrder': sortOrder,
      'isActive': isActive,
      'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
    };
  }

  /// Check if banner is currently valid
  bool get isCurrentlyValid {
    if (!isActive) return false;
    final now = DateTime.now();
    if (startDate != null && now.isBefore(startDate!)) return false;
    if (endDate != null && now.isAfter(endDate!)) return false;
    return true;
  }
}

/// Coupon model for discounts
class Coupon {
  final String code;
  final String? description;
  final String discountType; // percentage, fixed
  final double discountValue;
  final double? minOrderAmount;
  final double? maxDiscountAmount;
  final int? usageLimit;
  final int usageCount;
  final bool isActive;
  final DateTime? startDate;
  final DateTime? endDate;

  const Coupon({
    required this.code,
    this.description,
    required this.discountType,
    required this.discountValue,
    this.minOrderAmount,
    this.maxDiscountAmount,
    this.usageLimit,
    this.usageCount = 0,
    this.isActive = true,
    this.startDate,
    this.endDate,
  });

  factory Coupon.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Coupon.fromMap(data);
  }

  factory Coupon.fromMap(Map<String, dynamic> map) {
    return Coupon(
      code: map['code'] as String? ?? '',
      description: map['description'] as String?,
      discountType: map['discountType'] as String? ?? 'percentage',
      discountValue: (map['discountValue'] as num?)?.toDouble() ?? 0.0,
      minOrderAmount: (map['minOrderAmount'] as num?)?.toDouble(),
      maxDiscountAmount: (map['maxDiscountAmount'] as num?)?.toDouble(),
      usageLimit: map['usageLimit'] as int?,
      usageCount: map['usageCount'] as int? ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      startDate: (map['startDate'] as Timestamp?)?.toDate(),
      endDate: (map['endDate'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'description': description,
      'discountType': discountType,
      'discountValue': discountValue,
      'minOrderAmount': minOrderAmount,
      'maxDiscountAmount': maxDiscountAmount,
      'usageLimit': usageLimit,
      'usageCount': usageCount,
      'isActive': isActive,
      'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
    };
  }

  /// Check if coupon is valid
  bool get isValid {
    if (!isActive) return false;
    final now = DateTime.now();
    if (startDate != null && now.isBefore(startDate!)) return false;
    if (endDate != null && now.isAfter(endDate!)) return false;
    if (usageLimit != null && usageCount >= usageLimit!) return false;
    return true;
  }

  /// Calculate discount for a given order amount
  double calculateDiscount(double orderAmount) {
    if (!isValid) return 0;
    if (minOrderAmount != null && orderAmount < minOrderAmount!) return 0;

    double discount;
    if (discountType == 'percentage') {
      discount = orderAmount * (discountValue / 100);
    } else {
      discount = discountValue;
    }

    if (maxDiscountAmount != null && discount > maxDiscountAmount!) {
      discount = maxDiscountAmount!;
    }

    return discount;
  }
}
