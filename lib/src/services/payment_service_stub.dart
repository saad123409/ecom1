/// Stub for non-web platforms
library;

/// Opens Razorpay payment - Stub for mobile platforms
/// This should never be called on mobile since we use the native SDK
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
  // This is a stub - mobile platforms use native Razorpay SDK
  onFailure('Web payment method called on non-web platform');
}
