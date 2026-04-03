/// Web-specific Razorpay payment implementation
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('console.log')
external void _consoleLog(JSAny? message);

@JS('console.error')
external void _consoleError(JSAny? message);

/// Opens Razorpay payment on web platform
void openRazorpayPayment({
  required String keyId,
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
  try {
    _consoleLog('🔵 Dart: Opening Razorpay payment...'.toJS);
    _consoleLog('🔵 Key ID: $keyId'.toJS);
    _consoleLog('🔵 Order ID: $orderId'.toJS);
    _consoleLog('🔵 Amount: $amount paise'.toJS);
    
    // Get window object
    final window = globalContext;
    
    // Check if Razorpay is defined
    final razorpayCheck = window['Razorpay'];
    if (razorpayCheck == null) {
      _consoleError('❌ Razorpay is not defined on window!'.toJS);
      onFailure('Razorpay SDK not loaded. Please refresh the page.');
      return;
    }
    _consoleLog('✅ Razorpay SDK found'.toJS);

    // Build options as a Dart map, then convert to JS
    final optionsMap = <String, Object?>{
      'key': keyId,
      'amount': amount,
      'currency': 'INR',
      'order_id': orderId,
      'name': name,
      'description': description,
      'prefill': <String, Object?>{
        'email': prefillEmail,
        'contact': prefillContact,
        'name': prefillName,
      },
      'theme': <String, Object?>{
        'color': '#1A1A1A',
      },
    };

    final jsOptions = optionsMap.jsify() as JSObject;
    
    // Add handler function
    jsOptions.setProperty('handler'.toJS, ((JSObject response) {
      _consoleLog('✅ Payment handler called!'.toJS);
      try {
        final paymentId = (response['razorpay_payment_id'] as JSString?)?.toDart ?? '';
        final razorpayOrderId = (response['razorpay_order_id'] as JSString?)?.toDart ?? '';
        final signature = (response['razorpay_signature'] as JSString?)?.toDart ?? '';
        _consoleLog('Payment ID: $paymentId'.toJS);
        onSuccess(paymentId, razorpayOrderId, signature);
      } catch (e) {
        _consoleError('Error in handler: $e'.toJS);
        onFailure('Error processing payment');
      }
    }).toJS);
    
    // Add modal dismiss handler
    final modalOptions = <String, Object?>{}.jsify() as JSObject;
    modalOptions.setProperty('ondismiss'.toJS, (() {
      _consoleLog('Modal dismissed by user'.toJS);
      onFailure('Payment cancelled by user');
    }).toJS);
    jsOptions.setProperty('modal'.toJS, modalOptions);

    _consoleLog('🔵 Creating Razorpay instance...'.toJS);
    
    // Create Razorpay instance using globalContext
    final RazorpayClass = window['Razorpay'] as JSFunction;
    final razorpay = RazorpayClass.callAsConstructor<JSObject>(jsOptions);
    
    _consoleLog('🔵 Calling razorpay.open()...'.toJS);
    razorpay.callMethod('open'.toJS);
    _consoleLog('✅ Razorpay checkout opened!'.toJS);
    
  } catch (e) {
    _consoleError('❌ Razorpay error: $e'.toJS);
    onFailure('Failed to open payment: ${e.toString()}');
  }
}
