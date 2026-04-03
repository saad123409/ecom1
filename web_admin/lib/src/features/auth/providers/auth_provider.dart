/// Admin Auth Provider - Authentication with role-based access
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/constants.dart';
import '../models/admin_user.dart';

/// Firebase Auth instance provider
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Auth state stream provider
final adminAuthStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

/// Admin user data provider
final adminUserProvider = Provider<AdminUser?>((ref) {
  final authState = ref.watch(adminAuthStateProvider);
  final adminData = ref.watch(adminDataProvider);

  return authState.whenOrNull(
    data: (user) {
      if (user == null) return null;
      return adminData.valueOrNull;
    },
  );
});

/// Admin data from Firestore
final adminDataProvider = StreamProvider<AdminUser?>((ref) {
  final authState = ref.watch(adminAuthStateProvider);

  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);

      return FirebaseFirestore.instance
          .collection(FirestoreCollections.users)
          .doc(user.uid)
          .snapshots()
          .map((doc) {
        if (!doc.exists) return null;
        return AdminUser.fromFirestore(doc);
      });
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

/// Check if current user is admin
final isAdminProvider = Provider<bool>((ref) {
  final adminUser = ref.watch(adminDataProvider);
  return adminUser.valueOrNull?.isAdmin ?? false;
});

/// Admin auth state notifier
class AdminAuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AdminAuthNotifier(this._auth, this._firestore) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    _auth.authStateChanges().listen((user) {
      state = AsyncValue.data(user);
    });
  }

  /// Sign in with email and password
  Future<({bool success, String? error})> signIn(String email, String password) async {
    try {
      state = const AsyncValue.loading();
      print('🔐 Attempting login for: $email');

      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('✅ Firebase Auth successful, UID: ${credential.user?.uid}');

      if (credential.user == null) {
        state = const AsyncValue.data(null);
        return (success: false, error: 'Authentication failed');
      }

      // Check if user has admin role
      print('📄 Fetching user document...');
      final userDoc = await _firestore
          .collection(FirestoreCollections.users)
          .doc(credential.user!.uid)
          .get();
      print('📄 User doc exists: ${userDoc.exists}');

      if (!userDoc.exists) {
        print('❌ User document not found');
        await _auth.signOut();
        state = const AsyncValue.data(null);
        return (success: false, error: 'User not found in database');
      }

      final userData = userDoc.data()!;
      print('📋 User data: $userData');
      
      // Support both role formats: String ('admin') or Map ({admin: true})
      final roleValue = userData['role'];
      print('👤 Role value: $roleValue (type: ${roleValue.runtimeType})');
      bool isAdmin = false;
      if (roleValue is String) {
        isAdmin = roleValue == 'admin';
      } else if (roleValue is Map) {
        isAdmin = roleValue['admin'] == true;
      }
      print('🔑 Is Admin: $isAdmin');

      if (!isAdmin) {
        await _auth.signOut();
        state = const AsyncValue.data(null);
        return (success: false, error: 'Access denied. Admin privileges required.');
      }

      // Update last login timestamp
      await _firestore
          .collection(FirestoreCollections.users)
          .doc(credential.user!.uid)
          .update({
        'lastLoginAt': FieldValue.serverTimestamp(),
      });

      print('🎉 Login successful!');
      state = AsyncValue.data(credential.user);
      return (success: true, error: null);
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      state = const AsyncValue.data(null);
      return (success: false, error: _getAuthErrorMessage(e.code));
    } catch (e, stack) {
      print('❌ Unexpected error: $e');
      print('Stack: $stack');
      state = const AsyncValue.data(null);
      return (success: false, error: 'An unexpected error occurred: $e');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    state = const AsyncValue.data(null);
  }

  /// Get human-readable error message
  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      case 'network-request-failed':
        return 'Network error. Please check your connection';
      default:
        return 'Authentication failed';
    }
  }
}

/// Admin auth notifier provider
final adminAuthProvider = StateNotifierProvider<AdminAuthNotifier, AsyncValue<User?>>((ref) {
  return AdminAuthNotifier(
    ref.watch(firebaseAuthProvider),
    FirebaseFirestore.instance,
  );
});
