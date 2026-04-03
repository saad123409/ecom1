/// Phone Dialog - Phone number collection for checkout
/// Web & Mobile: Uses Firebase Phone OTP verification
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/services.dart';

/// Shows phone dialog and returns the user phone number on success
Future<String?> showPhoneOTPDialog(BuildContext context, WidgetRef ref) async {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _PhoneSheet(ref: ref),
  );
}

class _PhoneSheet extends StatefulWidget {
  final WidgetRef ref;

  const _PhoneSheet({required this.ref});

  @override
  State<_PhoneSheet> createState() => _PhoneSheetState();
}

class _PhoneSheetState extends State<_PhoneSheet> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _otpSent = false;
  String? _verificationId;
  String? _errorMessage;
  int _resendCountdown = 0;
  
  ConfirmationResult? _webConfirmationResult;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _startResendCountdown() {
    setState(() => _resendCountdown = 30);
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted && _resendCountdown > 0) {
        setState(() => _resendCountdown--);
        return true;
      }
      return false;
    });
  }

  Future<void> _handleContinue() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_otpSent) {
      await _sendOTP();
    } else {
      await _verifyOTP();
    }
  }

  Future<void> _sendOTP() async {
    final phone = '+91${_phoneController.text.trim()}';
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final auth = FirebaseAuth.instance;
      
      if (kIsWeb) {
        // Web: Use signInWithPhoneNumber (Firebase auto-handles reCAPTCHA)
        _webConfirmationResult = await auth.signInWithPhoneNumber(phone);
        setState(() {
          _isLoading = false;
          _otpSent = true;
        });
        _startResendCountdown();
      } else {
        // Mobile: Use verifyPhoneNumber
        await auth.verifyPhoneNumber(
          phoneNumber: phone,
          verificationCompleted: (PhoneAuthCredential credential) async {
            await _signInWithCredential(credential);
          },
          verificationFailed: (FirebaseAuthException e) {
            setState(() {
              _isLoading = false;
              _errorMessage = _getErrorMessage(e.code);
            });
          },
          codeSent: (String verificationId, int? resendToken) {
            setState(() {
              _isLoading = false;
              _otpSent = true;
              _verificationId = verificationId;
            });
            _startResendCountdown();
          },
          codeAutoRetrievalTimeout: (String verificationId) {
            _verificationId = verificationId;
          },
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = _getFirebaseError(e);
      });
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.length != 6) {
      setState(() => _errorMessage = 'Please enter a valid 6-digit OTP');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (kIsWeb && _webConfirmationResult != null) {
        // Web: Confirm with OTP
        final userCredential = await _webConfirmationResult!.confirm(_otpController.text.trim());
        await _createUserProfile(userCredential);
      } else if (_verificationId != null) {
        // Mobile: Create credential and sign in
        final credential = PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: _otpController.text.trim(),
        );
        await _signInWithCredential(credential);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = _getFirebaseError(e);
      });
    }
  }

  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    try {
      final auth = FirebaseAuth.instance;
      final userCredential = await auth.signInWithCredential(credential);
      await _createUserProfile(userCredential);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = _getFirebaseError(e);
      });
    }
  }

  Future<void> _createUserProfile(UserCredential userCredential) async {
    try {
      final firestoreService = widget.ref.read(firestoreServiceProvider);
      
      if (userCredential.user != null) {
        final existingUser = await firestoreService.getUserById(userCredential.user!.uid);
        
        if (existingUser == null) {
          // Create new user with phone number
          final newUser = AppUser(
            uid: userCredential.user!.uid,
            email: '',
            phone: userCredential.user!.phoneNumber,
            createdAt: DateTime.now(),
            isPhoneVerified: true,
          );
          await firestoreService.createOrUpdateUser(newUser);
        }
      }
      
      if (mounted) {
        Navigator.pop(context, _phoneController.text.trim());
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to create profile. Please try again.';
      });
    }
  }

  String _getFirebaseError(dynamic e) {
    if (e is FirebaseAuthException) {
      return _getErrorMessage(e.code);
    }
    final errorStr = e.toString().toLowerCase();
    if (errorStr.contains('invalid-verification-code') || errorStr.contains('invalid-code')) {
      return 'Invalid OTP. Please check and try again.';
    }
    if (errorStr.contains('session-expired')) {
      return 'OTP expired. Please request a new one.';
    }
    if (errorStr.contains('too-many-requests')) {
      return 'Too many attempts. Please try again later.';
    }
    if (errorStr.contains('quota-exceeded')) {
      return 'SMS limit reached. Please try again later.';
    }
    return 'Something went wrong. Please try again.';
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'invalid-phone-number':
        return 'Invalid phone number. Please check and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later.';
      case 'invalid-verification-code':
        return 'Invalid OTP. Please check and try again.';
      case 'session-expired':
        return 'OTP expired. Please request a new one.';
      default:
        return 'Failed to send OTP. Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withAlpha(26),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.phone_android,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _otpSent ? 'Verify OTP' : 'Enter Phone Number',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _otpSent 
                            ? 'Enter the 6-digit OTP sent to +91 ${_phoneController.text}'
                            : 'We\'ll send you an OTP to verify',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Error Message
            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: AppTheme.errorColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: AppTheme.errorColor, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Phone Number Input
            if (!_otpSent) ...[
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: const Icon(Icons.phone),
                  prefixText: '+91 ',
                  counterText: '',
                  hintText: '9876543210',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  if (value.length != 10) {
                    return 'Please enter a valid 10-digit number';
                  }
                  return null;
                },
              ),
            ],

            // OTP Input
            if (_otpSent) ...[
              TextFormField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Enter OTP',
                  counterText: '',
                  hintText: '000000',
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _resendCountdown > 0 ? null : () {
                  setState(() {
                    _otpSent = false;
                    _otpController.clear();
                  });
                  _sendOTP();
                },
                child: Text(
                  _resendCountdown > 0 
                      ? 'Resend OTP in ${_resendCountdown}s'
                      : 'Resend OTP',
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Submit Button
            ElevatedButton(
              onPressed: _isLoading ? null : _handleContinue,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_otpSent ? 'Verify & Continue' : 'Send OTP'),
            ),
            
            const SizedBox(height: 12),
            
            // Change Number Button
            if (_otpSent)
              TextButton(
                onPressed: _isLoading ? null : () {
                  setState(() {
                    _otpSent = false;
                    _otpController.clear();
                    _errorMessage = null;
                    _webConfirmationResult = null;
                    _verificationId = null;
                  });
                },
                child: const Text('Change Phone Number'),
              ),
          ],
        ),
      ),
    );
  }
}
