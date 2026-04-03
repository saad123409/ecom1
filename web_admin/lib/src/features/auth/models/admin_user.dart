/// Admin User Model
library;

import 'package:cloud_firestore/cloud_firestore.dart';

/// Admin user model with role information
class AdminUser {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final Map<String, bool> role;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;

  const AdminUser({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.role,
    this.createdAt,
    this.lastLoginAt,
  });

  /// Check if user has admin role
  bool get isAdmin => role['admin'] == true;

  /// Check if user has super admin role
  bool get isSuperAdmin => role['superAdmin'] == true;

  /// Create from Firestore document
  factory AdminUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AdminUser(
      id: doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String?,
      photoUrl: data['photoUrl'] as String?,
      role: Map<String, bool>.from(data['role'] as Map? ?? {}),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Create from Map
  factory AdminUser.fromMap(Map<String, dynamic> map, String id) {
    return AdminUser(
      id: id,
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String?,
      photoUrl: map['photoUrl'] as String?,
      role: Map<String, bool>.from(map['role'] as Map? ?? {}),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      lastLoginAt: (map['lastLoginAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'role': role,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'lastLoginAt': lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : null,
    };
  }

  /// Copy with
  AdminUser copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    Map<String, bool>? role,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return AdminUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}
