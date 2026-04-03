/// Admin Category Model
library;

import 'package:cloud_firestore/cloud_firestore.dart';

class AdminCategory {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String? imageUrl;
  final String? parentId;
  final int sortOrder;
  final bool isActive;
  final int productCount;
  final String? icon;
  final bool isSpecial;
  final DateTime createdAt;

  const AdminCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.description = '',
    this.imageUrl,
    this.parentId,
    this.sortOrder = 0,
    this.isActive = true,
    this.productCount = 0,
    this.icon,
    this.isSpecial = false,
    required this.createdAt,
  });

  bool get isParent => parentId == null || parentId!.isEmpty;

  factory AdminCategory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AdminCategory(
      id: doc.id,
      name: data['name'] as String? ?? '',
      slug: data['slug'] as String? ?? '',
      description: data['description'] as String? ?? '',
      imageUrl: data['imageUrl'] as String?,
      parentId: data['parentId'] as String?,
      sortOrder: data['sortOrder'] as int? ?? 0,
      isActive: data['isActive'] as bool? ?? true,
      productCount: data['productCount'] as int? ?? 0,
      icon: data['icon'] as String?,
      isSpecial: data['isSpecial'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'slug': slug,
      'description': description,
      'imageUrl': imageUrl,
      'parentId': parentId,
      'sortOrder': sortOrder,
      'isActive': isActive,
      'productCount': productCount,
      'icon': icon,
      'isSpecial': isSpecial,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AdminCategory copyWith({
    String? name,
    String? slug,
    String? description,
    String? imageUrl,
    String? parentId,
    int? sortOrder,
    bool? isActive,
    int? productCount,
    String? icon,
    bool? isSpecial,
  }) {
    return AdminCategory(
      id: id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      parentId: parentId ?? this.parentId,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      productCount: productCount ?? this.productCount,
      icon: icon ?? this.icon,
      isSpecial: isSpecial ?? this.isSpecial,
      createdAt: createdAt,
    );
  }
}
