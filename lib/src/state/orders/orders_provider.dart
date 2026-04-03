/// Orders Provider - Order state management
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_constants.dart';
import '../../models/models.dart';
import '../../services/services.dart';
import '../auth/auth_provider.dart';
import '../cart/cart_provider.dart';

/// Provider for user orders
final ordersProvider = FutureProvider<List<Order>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];

  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getOrders(userId);
});

/// Provider for single order details
final orderDetailProvider =
    FutureProvider.family<Order?, String>((ref, orderId) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getOrderById(orderId);
});

/// Stream provider for order updates
final orderStreamProvider =
    StreamProvider.family<Order?, String>((ref, orderId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamOrder(orderId);
});

/// Checkout state
class CheckoutState {
  final Address? selectedAddress;
  final String shippingMethod; // standard, express
  final double shippingCost;
  final bool isProcessing;
  final String? error;
  final String? razorpayOrderId;
  final Order? completedOrder;

  const CheckoutState({
    this.selectedAddress,
    this.shippingMethod = 'standard',
    this.shippingCost = AppConstants.standardShippingCost,
    this.isProcessing = false,
    this.error,
    this.razorpayOrderId,
    this.completedOrder,
  });

  CheckoutState copyWith({
    Address? selectedAddress,
    String? shippingMethod,
    double? shippingCost,
    bool? isProcessing,
    String? error,
    String? razorpayOrderId,
    Order? completedOrder,
  }) {
    return CheckoutState(
      selectedAddress: selectedAddress ?? this.selectedAddress,
      shippingMethod: shippingMethod ?? this.shippingMethod,
      shippingCost: shippingCost ?? this.shippingCost,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error,
      razorpayOrderId: razorpayOrderId ?? this.razorpayOrderId,
      completedOrder: completedOrder ?? this.completedOrder,
    );
  }

  /// Calculate total including shipping and discount
  double calculateTotal(double subtotal, double discount) {
    return subtotal + shippingCost - discount;
  }

  /// Check if free shipping applies
  bool isFreeShipping(double subtotal) {
    return subtotal >= AppConstants.freeShippingThreshold;
  }

  /// Get effective shipping cost
  double getEffectiveShippingCost(double subtotal) {
    if (isFreeShipping(subtotal)) return 0;
    return shippingCost;
  }
}

/// Checkout notifier
class CheckoutNotifier extends StateNotifier<CheckoutState> {
  final PaymentService _paymentService;
  final FirestoreService _firestoreService;
  final Ref _ref;

  CheckoutNotifier(
    this._paymentService,
    this._firestoreService,
    this._ref,
  ) : super(const CheckoutState());

  /// Set selected address
  void selectAddress(Address address) {
    state = state.copyWith(selectedAddress: address);
  }

  /// Set shipping method
  void setShippingMethod(String method) {
    final cost = method == 'express'
        ? AppConstants.expressShippingCost
        : AppConstants.standardShippingCost;
    state = state.copyWith(shippingMethod: method, shippingCost: cost);
  }

  /// Initialize checkout with default address
  void initializeWithAddress(Address? defaultAddress) {
    if (defaultAddress != null) {
      state = state.copyWith(selectedAddress: defaultAddress);
    }
  }

  /// Create Razorpay order
  Future<bool> createPaymentOrder({List<CartItem>? cartItems}) async {
    print('💳 createPaymentOrder called, passed cartItems: ${cartItems?.length ?? 'null'}');
    final userId = _ref.read(currentUserIdProvider);
    if (userId == null) {
      print('💳 createPaymentOrder: No user ID');
      state = state.copyWith(error: 'Please login to continue');
      return false;
    }
    print('💳 createPaymentOrder: userId = $userId');

    final address = state.selectedAddress;
    if (address == null) {
      print('💳 createPaymentOrder: No address selected');
      state = state.copyWith(error: 'Please select a shipping address');
      return false;
    }
    print('💳 createPaymentOrder: address = ${address.name}');

    state = state.copyWith(isProcessing: true, error: null);

    try {
      // Use passed cart items if available, otherwise read from provider
      final items = cartItems ?? _ref.read(cartProvider).items;
      print('💳 createPaymentOrder: items count = ${items.length}');
      if (items.isEmpty) {
        print('💳 createPaymentOrder: ERROR - items is empty!');
        state = state.copyWith(isProcessing: false, error: 'Cart is empty');
        return false;
      }
      
      final couponState = _ref.read(couponProvider);
      final subtotal = items.fold(0.0, (sum, item) => sum + item.totalPrice);
      final shippingCost = state.getEffectiveShippingCost(subtotal);
      final total = subtotal + shippingCost - couponState.discount;

      final orderResponse = await _paymentService.createOrder(
        uid: userId,
        items: items,
        totalAmount: total,
        shippingAddress: address,
        couponCode: couponState.coupon?.code,
      );

      print('💳 createPaymentOrder: Order created! orderId = ${orderResponse.orderId}');
      state = state.copyWith(
        isProcessing: false,
        razorpayOrderId: orderResponse.orderId,
      );

      return true;
    } catch (e) {
      print('💳 createPaymentOrder: ERROR - $e');
      state = state.copyWith(
        isProcessing: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Open Razorpay payment
  void openPayment({
    required String userEmail,
    required String userPhone,
    String? userName,
  }) {
    if (state.razorpayOrderId == null) {
      state = state.copyWith(error: 'Order not created. Please try again.');
      return;
    }

    // This will be called from the UI after payment service is initialized
    // The actual payment opening is handled by the UI
  }

  /// Handle payment success
  Future<void> handlePaymentSuccess({
    required String paymentId,
    required String orderId,
    required String signature,
  }) async {
    final userId = _ref.read(currentUserIdProvider);
    if (userId == null) return;

    state = state.copyWith(isProcessing: true, error: null);

    try {
      final result = await _paymentService.verifyPayment(
        razorpayPaymentId: paymentId,
        razorpayOrderId: orderId,
        razorpaySignature: signature,
        uid: userId,
      );

      if (result.success && result.orderId != null) {
        // Clear cart after successful order
        await _ref.read(cartProvider.notifier).clearCart();
        
        // Remove applied coupon
        _ref.read(couponProvider.notifier).removeCoupon();

        // Fetch the created order
        final order = await _firestoreService.getOrderById(result.orderId!);

        state = state.copyWith(
          isProcessing: false,
          completedOrder: order,
        );
      } else {
        state = state.copyWith(
          isProcessing: false,
          error: result.message ?? 'Payment verification failed',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Payment verification failed. Please contact support.',
      );
    }
  }

  /// Handle payment failure
  void handlePaymentFailure(String message) {
    state = state.copyWith(
      isProcessing: false,
      error: message,
    );
  }

  /// Reset checkout state
  void reset() {
    state = const CheckoutState();
  }
}

/// Checkout provider
final checkoutProvider =
    StateNotifierProvider<CheckoutNotifier, CheckoutState>((ref) {
  return CheckoutNotifier(
    ref.watch(paymentServiceProvider),
    ref.watch(firestoreServiceProvider),
    ref,
  );
});

/// Provider for order total calculation
final orderTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  final checkout = ref.watch(checkoutProvider);
  final coupon = ref.watch(couponProvider);

  final subtotal = cart.subtotal;
  final shippingCost = checkout.getEffectiveShippingCost(subtotal);
  final discount = coupon.discount;

  return subtotal + shippingCost - discount;
});

/// Provider for checking if checkout is ready
final isCheckoutReadyProvider = Provider<bool>((ref) {
  final cart = ref.watch(cartProvider);
  final checkout = ref.watch(checkoutProvider);
  final isLoggedIn = ref.watch(isLoggedInProvider);

  return cart.isNotEmpty && checkout.selectedAddress != null && isLoggedIn;
});
