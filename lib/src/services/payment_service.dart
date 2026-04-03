/// Payment Service - Razorpay integration via Cloud Functions
library;

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

// Conditional import for web
import 'payment_service_web.dart' if (dart.library.io) 'payment_service_stub.dart' as web_payment;

import '../core/config/app_constants.dart';
import '../models/models.dart';

/// Payment Service Provider
final paymentServiceProvider = Provider<PaymentService>((ref) {
  return PaymentService();
});

/// Razorpay Order Response
class RazorpayOrderResponse {
  final String orderId;
  final int amount;
  final String currency;
  final String keyId;
  final String? receipt;

  RazorpayOrderResponse({
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.keyId,
    this.receipt,
  });

  factory RazorpayOrderResponse.fromJson(Map<String, dynamic> json) {
    return RazorpayOrderResponse(
      orderId: (json['razorpayOrderId'] ?? json['orderId']) as String,
      amount: json['amount'] as int,
      currency: json['currency'] as String? ?? 'INR',
      keyId: json['keyId'] as String,
      receipt: json['receipt'] as String?,
    );
  }
}

/// Payment Verification Result
class PaymentVerificationResult {
  final bool success;
  final String? orderId;
  final String? message;
  final String? errorCode;

  PaymentVerificationResult({
    required this.success,
    this.orderId,
    this.message,
    this.errorCode,
  });

  factory PaymentVerificationResult.fromJson(Map<String, dynamic> json) {
    return PaymentVerificationResult(
      success: json['success'] as bool? ?? false,
      orderId: json['orderId'] as String?,
      message: json['message'] as String?,
      errorCode: json['errorCode'] as String?,
    );
  }
}

/// Payment Service for handling Razorpay payments
class PaymentService {
  Razorpay? _razorpay;

  // Callbacks
  Function(PaymentSuccessResponse)? _onSuccess;
  Function(PaymentFailureResponse)? _onFailure;
  Function(ExternalWalletResponse)? _onExternalWallet;

  /// Initialize Razorpay (for mobile platforms)
  void initRazorpay({
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onFailure,
    Function(ExternalWalletResponse)? onExternalWallet,
  }) {
    if (kIsWeb) return; // Web uses JS checkout

    _onSuccess = onSuccess;
    _onFailure = onFailure;
    _onExternalWallet = onExternalWallet;

    _razorpay = Razorpay();
    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _onSuccess?.call(response);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _onFailure?.call(response);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _onExternalWallet?.call(response);
  }

  /// Dispose Razorpay
  void dispose() {
    _razorpay?.clear();
  }

  /// Create Razorpay order via Cloud Function
  Future<RazorpayOrderResponse> createOrder({
    required String uid,
    required List<CartItem> items,
    required double totalAmount,
    required Address shippingAddress,
    String? couponCode,
  }) async {
    try {
      final callable = FirebaseFunctions.instance.httpsCallable('createRazorpayOrder');
      
      final result = await callable.call<Map<String, dynamic>>({
        'uid': uid,
        'cartItems': items.map((item) => {
          'productId': item.productId,
          'title': item.title,
          'price': item.price,
          'quantity': item.quantity,
          'variantId': item.variantId,
        }).toList(),
        'totalAmount': totalAmount,
        'shippingAddress': shippingAddress.toMap(),
        'couponCode': couponCode,
      });

      final data = result.data;
      return RazorpayOrderResponse.fromJson(Map<String, dynamic>.from(data));
    } on FirebaseFunctionsException catch (e) {
      throw PaymentException(
        code: e.code,
        message: e.message ?? 'Failed to create order',
      );
    } catch (e) {
      throw PaymentException(
        code: 'NETWORK_ERROR',
        message: 'Unable to connect to payment server. Please try again.',
      );
    }
  }

  /// Open Razorpay checkout (mobile)
  void openCheckout({
    required RazorpayOrderResponse order,
    required String userEmail,
    required String userPhone,
    String? userName,
    String? description,
  }) {
    if (kIsWeb) {
      throw PaymentException(
        code: 'PLATFORM_ERROR',
        message: 'Use web checkout for web platform',
      );
    }

    final options = {
      'key': order.keyId,
      'amount': order.amount,
      'currency': order.currency,
      'order_id': order.orderId,
      'name': AppConstants.appName,
      'description': description ?? 'Order Payment',
      'prefill': {
        'email': userEmail,
        'contact': userPhone,
        'name': userName ?? '',
      },
      'theme': {
        'color': '#1A1A1A',
      },
      'modal': {
        'confirm_close': true,
      },
    };

    _razorpay?.open(options);
  }

  /// Verify payment via Cloud Function
  Future<PaymentVerificationResult> verifyPayment({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required String uid,
  }) async {
    try {
      final callable = FirebaseFunctions.instance.httpsCallable('verifyRazorpayPayment');
      
      final result = await callable.call<Map<String, dynamic>>({
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_order_id': razorpayOrderId,
        'razorpay_signature': razorpaySignature,
        'uid': uid,
      });

      final data = Map<String, dynamic>.from(result.data);
      return PaymentVerificationResult.fromJson(data);
    } on FirebaseFunctionsException catch (e) {
      return PaymentVerificationResult(
        success: false,
        message: e.message ?? 'Payment verification failed',
        errorCode: e.code,
      );
    } catch (e) {
      return PaymentVerificationResult(
        success: false,
        message: 'Unable to verify payment. Please contact support.',
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// Get web checkout script URL
  String get webCheckoutScriptUrl => 'https://checkout.razorpay.com/v1/checkout.js';

  /// Open payment - unified method for web and mobile
  void openPayment({
    required String orderId,
    required int amount, // in paise
    required String name,
    required String description,
    String prefillEmail = '',
    String prefillContact = '',
    String prefillName = '',
    required Function(String paymentId, String orderId, String signature) onSuccess,
    required Function(String message) onFailure,
  }) {
    if (kIsWeb) {
      // For web, we need to use JavaScript interop
      // The web implementation will be handled separately via JS
      _openWebPayment(
        orderId: orderId,
        amount: amount,
        name: name,
        description: description,
        prefillEmail: prefillEmail,
        prefillContact: prefillContact,
        prefillName: prefillName,
        onSuccess: onSuccess,
        onFailure: onFailure,
      );
    } else {
      // Mobile - use native SDK
      // Ensure Razorpay is initialized
      _razorpay ??= Razorpay();
      
      // Set up callbacks
      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) {
        onSuccess(
          response.paymentId ?? '',
          response.orderId ?? orderId,
          response.signature ?? '',
        );
      });
      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
        onFailure(response.message ?? 'Payment failed');
      });
      
      final options = {
        'key': AppConstants.razorpayKeyId,
        'amount': amount,
        'currency': 'INR',
        'order_id': orderId,
        'name': name,
        'description': description,
        'prefill': {
          'email': prefillEmail,
          'contact': prefillContact,
          'name': prefillName,
        },
        'theme': {
          'color': '#1A1A1A',
        },
      };

      _razorpay!.open(options);
    }
  }

  void _openWebPayment({
    required String orderId,
    required int amount,
    required String name,
    required String description,
    required String prefillEmail,
    required String prefillContact,
    required String prefillName,
    required Function(String paymentId, String orderId, String signature) onSuccess,
    required Function(String message) onFailure,
  }) {
    print('🌐 _openWebPayment called');
    print('🌐 Key: ${AppConstants.razorpayKeyId}');
    print('🌐 Order ID: $orderId');
    print('🌐 Amount: $amount paise');
    
    web_payment.openRazorpayPayment(
      keyId: AppConstants.razorpayKeyId,
      orderId: orderId,
      amount: amount,
      name: name,
      description: description,
      prefillEmail: prefillEmail,
      prefillContact: prefillContact,
      prefillName: prefillName,
      onSuccess: onSuccess,
      onFailure: onFailure,
    );
  }

  /// Generate web checkout options JSON
  Map<String, dynamic> getWebCheckoutOptions({
    required RazorpayOrderResponse order,
    required String userEmail,
    required String userPhone,
    String? userName,
    String? description,
    required String callbackUrl,
  }) {
    return {
      'key': order.keyId,
      'amount': order.amount,
      'currency': order.currency,
      'order_id': order.orderId,
      'name': AppConstants.appName,
      'description': description ?? 'Order Payment',
      'prefill': {
        'email': userEmail,
        'contact': userPhone,
        'name': userName ?? '',
      },
      'theme': {
        'color': '#1A1A1A',
      },
      'callback_url': callbackUrl,
      'modal': {
        'escape': false,
        'ondismiss': 'function() { console.log("Checkout closed"); }',
      },
    };
  }
}

/// Custom Payment Exception
class PaymentException implements Exception {
  final String code;
  final String message;

  PaymentException({
    required this.code,
    required this.message,
  });

  @override
  String toString() => message;
}
