/// Auth Provider - Authentication state management
library;

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/models.dart';
import '../../services/services.dart';

/// Stream provider for Firebase auth state changes
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

/// Provider for current user from Firestore
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final authState = ref.watch(authStateProvider);
  final firestoreService = ref.watch(firestoreServiceProvider);

  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return firestoreService.streamUser(user.uid);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

/// Provider for checking if user is logged in
final isLoggedInProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.valueOrNull != null;
});

/// Provider for current user ID
final currentUserIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.valueOrNull?.uid;
});

/// Auth notifier for managing auth operations
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final AuthService _authService;
  final FirestoreService _firestoreService;

  AuthNotifier(this._authService, this._firestoreService)
      : super(const AsyncValue.data(null));

  /// Sign in with email and password
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Register with email and password
  Future<bool> registerWithEmail({
    required String email,
    required String password,
    String? name,
    String? phone,
  }) async {
    state = const AsyncValue.loading();
    try {
      final credential = await _authService.registerWithEmail(
        email: email,
        password: password,
        displayName: name,
      );

      // Create user document in Firestore
      if (credential.user != null) {
        final user = AppUser(
          uid: credential.user!.uid,
          name: name,
          email: email,
          phone: phone,
          createdAt: DateTime.now(),
          isEmailVerified: credential.user!.emailVerified,
        );
        await _firestoreService.createOrUpdateUser(user);
      }

      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await _authService.signOut();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    state = const AsyncValue.loading();
    try {
      final credential = await _authService.signInWithGoogle();
      
      // Create or update user document in Firestore
      if (credential.user != null) {
        final user = AppUser(
          uid: credential.user!.uid,
          name: credential.user!.displayName,
          email: credential.user!.email ?? '',
          phone: credential.user!.phoneNumber,
          photoUrl: credential.user!.photoURL,
          createdAt: DateTime.now(),
          isEmailVerified: credential.user!.emailVerified,
        );
        await _firestoreService.createOrUpdateUser(user);
      }
      
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    state = const AsyncValue.loading();
    try {
      await _authService.sendPasswordResetEmail(email);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    required String uid,
    String? name,
    String? phone,
    String? photoUrl,
  }) async {
    state = const AsyncValue.loading();
    try {
      // Update Firebase Auth profile
      if (name != null || photoUrl != null) {
        await _authService.updateProfile(
          displayName: name,
          photoURL: photoUrl,
        );
      }

      // Update Firestore user document
      final currentUser = await _firestoreService.getUserById(uid);
      if (currentUser != null) {
        await _firestoreService.createOrUpdateUser(
          currentUser.copyWith(
            name: name ?? currentUser.name,
            phone: phone ?? currentUser.phone,
            photoUrl: photoUrl ?? currentUser.photoUrl,
          ),
        );
      }

      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Add or update address
  Future<bool> updateAddresses(String uid, List<Address> addresses) async {
    state = const AsyncValue.loading();
    try {
      await _firestoreService.updateUserAddresses(uid, addresses);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Reset state
  void reset() {
    state = const AsyncValue.data(null);
  }

  /// Send OTP to phone number via Firebase Phone Auth
  Future<String?> sendOTP(String phoneNumber) async {
    state = const AsyncValue.loading();
    try {
      final completer = Completer<String?>();

      await _authService.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification on Android
          try {
            final userCredential = await _authService.signInWithPhoneCredential(credential);
            await _ensureUserProfile(userCredential);
            if (!completer.isCompleted) completer.complete(null);
          } catch (e) {
            if (!completer.isCompleted) completer.completeError(e);
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          if (!completer.isCompleted) completer.completeError(e);
        },
        codeSent: (String verificationId, int? resendToken) {
          if (!completer.isCompleted) completer.complete(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Do nothing — we already resolved in codeSent
        },
      );

      final result = await completer.future;
      state = const AsyncValue.data(null);
      return result;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// Verify OTP with Firebase Phone Auth
  Future<bool> verifyOTP({
    required String verificationId,
    required String otp,
  }) async {
    state = const AsyncValue.loading();
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      final userCredential = await _authService.signInWithPhoneCredential(credential);
      await _ensureUserProfile(userCredential);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// Ensure a Firestore user profile exists for the signed-in user
  Future<void> _ensureUserProfile(UserCredential userCredential) async {
    final user = userCredential.user;
    if (user == null) return;

    final existing = await _firestoreService.getUserById(user.uid);
    if (existing == null) {
      final newUser = AppUser(
        uid: user.uid,
        email: user.email ?? '',
        phone: user.phoneNumber,
        createdAt: DateTime.now(),
        isPhoneVerified: true,
      );
      await _firestoreService.createOrUpdateUser(newUser);
    }
  }

  /// Delete user account and all associated data (Required for Play Store compliance)
  Future<bool> deleteAccount() async {
    state = const AsyncValue.loading();
    try {
      final uid = _authService.currentUserId;
      if (uid == null) {
        throw Exception('No user logged in');
      }

      // Delete user data from Firestore first
      await _firestoreService.deleteUserData(uid);

      // Then delete the Firebase Auth account
      await _authService.deleteAccount();

      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

/// Provider for auth notifier
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(
    ref.watch(authServiceProvider),
    ref.watch(firestoreServiceProvider),
  );
});
