/// Checkout Page - Address selection, shipping, and payment processing
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/router/app_router.dart';
import '../../core/config/app_constants.dart';
import '../../models/models.dart';
import '../../state/state.dart';
import '../../services/firestore_service.dart';
import '../../services/payment_service.dart';
import '../widgets/phone_otp_dialog.dart';

/// Checkout page with address, shipping, and payment sections
class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  int _currentStep = 0;
  Address? _selectedAddress;
  String _paymentMethod = 'razorpay';
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadDefaultAddress();
  }

  void _loadDefaultAddress() {
    final userAsync = ref.read(currentUserProvider);
    userAsync.whenData((user) {
      if (user != null && user.addresses.isNotEmpty) {
        setState(() {
          _selectedAddress = user.addresses.firstWhere(
            (a) => a.isDefault,
            orElse: () => user.addresses.first,
          );
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final couponState = ref.watch(couponProvider);

    if (cart.items.isEmpty) {
      return _EmptyCheckoutState();
    }

    final subtotal = cart.subtotal;
    final discount = couponState.discount;
    final shipping = 50.0;  // Standard delivery ₹50
    final total = subtotal - discount + shipping;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Progress Steps
          _CheckoutProgress(currentStep: _currentStep),

          // Content
          Expanded(
            child: IndexedStack(
              index: _currentStep,
              children: [
                // Step 1: Address
                _AddressStep(
                  selectedAddress: _selectedAddress,
                  onAddressSelected: (address) {
                    setState(() => _selectedAddress = address);
                  },
                ),

                // Step 2: Payment
                _PaymentStep(
                  selectedMethod: _paymentMethod,
                  cartItems: cart.items,
                  onMethodSelected: (method) {
                    setState(() => _paymentMethod = method);
                  },
                ),
              ],
            ),
          ),

          // Summary & Continue Button
          _CheckoutSummary(
            subtotal: subtotal,
            discount: discount,
            shipping: shipping,
            total: total,
            currentStep: _currentStep,
            canContinue: _canContinue(),
            isProcessing: _isProcessing,
            onContinue: _handleContinue,
            onBack: _currentStep > 0 ? () => setState(() => _currentStep--) : null,
          ),
        ],
      ),
    );
  }

  bool _canContinue() {
    switch (_currentStep) {
      case 0:
        return _selectedAddress != null;
      case 1:
        return _paymentMethod.isNotEmpty;
      default:
        return false;
    }
  }

  Future<void> _handleContinue() async {
    if (_currentStep < 1) {
      setState(() => _currentStep++);
      return;
    }

    // Final step - Process payment
    await _processPayment();
  }

  Future<void> _processPayment() async {
    if (_selectedAddress == null) {
      _showError('Please select a delivery address');
      return;
    }

    // Save cart items before any auth changes
    final cartItems = List<CartItem>.from(ref.read(cartProvider).items);
    if (cartItems.isEmpty) {
      _showError('Cart cannot be empty');
      return;
    }

    // Check if user is logged in
    String? userId = ref.read(currentUserIdProvider);
    String? guestPhone;
    
    // If not logged in, show phone dialog for OTP verification
    if (userId == null) {
      final phoneResult = await showPhoneOTPDialog(context, ref);
      if (phoneResult == null) {
        // User cancelled
        return;
      }
      
      // After OTP verification, user should now be logged in (both web and mobile)
      // Wait a moment for auth state to propagate
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Refresh user ID - should be logged in now after OTP
      userId = ref.read(currentUserIdProvider);
      guestPhone = phoneResult;  // Keep phone for reference
      
      if (userId == null) {
        _showError('Verification failed. Please try again.');
        return;
      }
      
      // Restore cart items after login (they get cleared when provider rebuilds)
      final currentCart = ref.read(cartProvider);
      if (currentCart.items.isEmpty && cartItems.isNotEmpty) {
        print('🛒 Restoring ${cartItems.length} cart items after login');
        for (final item in cartItems) {
          await ref.read(cartProvider.notifier).addItem(item);
        }
        // Wait for state to update
        await Future.delayed(const Duration(milliseconds: 200));
      }
    }

    setState(() => _isProcessing = true);

    try {
      // Use the saved cartItems instead of reading from provider again
      // This ensures we have the items even if provider state is still syncing
      final cartItemsToUse = ref.read(cartProvider).items.isEmpty ? cartItems : ref.read(cartProvider).items;
      
      // Double check cart is not empty
      if (cartItemsToUse.isEmpty) {
        _showError('Cart cannot be empty');
        setState(() => _isProcessing = false);
        return;
      }
      
      // Calculate totals using our saved items
      final subtotal = cartItemsToUse.fold(0.0, (sum, item) => sum + item.totalPrice);
      final couponState = ref.read(couponProvider);
      final discount = couponState.discount;
      final shipping = 50.0;  // Standard delivery
      final total = subtotal - discount + shipping;

      if (_paymentMethod == 'cod') {
        // Cash on Delivery - Create order directly
        final success = await _createCODOrder(
          userId ?? 'guest_${DateTime.now().millisecondsSinceEpoch}', 
          total,
          cartItemsToUse,
          subtotal,
          guestPhone: guestPhone,
        );
        if (success && mounted) {
          ref.read(cartProvider.notifier).clearCart();
          ref.read(couponProvider.notifier).removeCoupon();
          
          // Show success and go to home for guest, or orders for logged in
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRouter.orders,
            (route) => route.isFirst,
          );
          _showSuccess('Order placed successfully! Pay ₹${total.toStringAsFixed(0)} on delivery.');
                }
      } else {
        // Razorpay payment - user should be authenticated after OTP
        print('💳 Razorpay: Starting with ${cartItemsToUse.length} cart items');
        ref.read(checkoutProvider.notifier).selectAddress(_selectedAddress!);
        final success = await ref.read(checkoutProvider.notifier).createPaymentOrder(cartItems: cartItemsToUse);
        print('💳 Razorpay: createPaymentOrder returned $success');
        
        if (success && mounted) {
          // Open Razorpay payment
          final checkoutState = ref.read(checkoutProvider);
          if (checkoutState.razorpayOrderId != null) {
            await _openRazorpayPayment(userId, checkoutState.razorpayOrderId!, cartItemsToUse, subtotal);
          } else {
            _showError('Failed to create payment order. Please try again.');
          }
        } else {
          final error = ref.read(checkoutProvider).error;
          _showError(error ?? 'Failed to create order. Please try again.');
        }
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _openRazorpayPayment(String userId, String orderId, List<CartItem> cartItems, double subtotal) async {
    try {
      print('🔵 _openRazorpayPayment called with orderId: $orderId');
      final user = ref.read(currentUserProvider).valueOrNull;
      final couponState = ref.read(couponProvider);
      final total = subtotal - couponState.discount + 50.0; // Including shipping
      
      print('🔵 Total amount: $total, in paise: ${(total * 100).toInt()}');
      
      final paymentService = ref.read(paymentServiceProvider);
      
      paymentService.openPayment(
        orderId: orderId,
        amount: (total * 100).toInt(), // Amount in paise
        name: 'Shopistr',
        description: 'Order Payment',
        prefillEmail: user?.email ?? '',
        prefillContact: user?.phone ?? _selectedAddress?.phone ?? '',
        prefillName: user?.name ?? _selectedAddress?.name ?? '',
        onSuccess: (paymentId, razorpayOrderId, signature) async {
          print('✅ Payment success! paymentId: $paymentId');
          // Handle success
          await ref.read(checkoutProvider.notifier).handlePaymentSuccess(
            paymentId: paymentId,
            orderId: razorpayOrderId,
            signature: signature,
          );
          
          if (mounted) {
            ref.read(cartProvider.notifier).clearCart();
            ref.read(couponProvider.notifier).removeCoupon();
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRouter.orders,
              (route) => route.isFirst,
            );
            _showSuccess('Payment successful! Order placed.');
          }
        },
        onFailure: (message) {
          ref.read(checkoutProvider.notifier).handlePaymentFailure(message);
          _showError('Payment failed: $message');
        },
      );
    } catch (e) {
      _showError('Failed to open payment: ${e.toString()}');
    }
  }

  Future<bool> _createCODOrder(String userId, double total, List<CartItem> cartItems, double subtotal, {String? guestPhone}) async {
    try {
      final couponState = ref.read(couponProvider);
      final firestoreService = ref.read(firestoreServiceProvider);

      // Create order items from cart
      final orderItems = cartItems.map((item) => OrderItem.fromCartItem(item)).toList();

      // Update address with guest phone if provided
      Address shippingAddress = _selectedAddress!;
      if (guestPhone != null && guestPhone.isNotEmpty) {
        shippingAddress = shippingAddress.copyWith(
          phone: '+91$guestPhone',
        );
      }

      // Create the order
      final order = Order(
        orderId: '',  // Will be set by Firestore
        uid: userId,
        items: orderItems,
        subtotal: subtotal,
        shippingCost: 50.0,
        discount: couponState.discount,
        totalAmount: total,
        status: OrderStatus.pending,
        paymentStatus: PaymentStatus.pending,  // COD - pay on delivery
        shippingAddress: shippingAddress,
        couponCode: couponState.coupon?.code,
        createdAt: DateTime.now(),
      );

      await firestoreService.createOrder(order);
      return true;
    } catch (e) {
      _showError('Failed to create order: ${e.toString()}');
      return false;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }
}

class _EmptyCheckoutState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: AppTheme.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Your cart is empty',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Continue Shopping'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutProgress extends StatelessWidget {
  final int currentStep;

  const _CheckoutProgress({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: AppTheme.surfaceColor,
      child: Row(
        children: [
          _buildStep(0, 'Address', Icons.location_on_outlined),
          _buildConnector(0),
          _buildStep(1, 'Payment', Icons.payment_outlined),
        ],
      ),
    );
  }

  Widget _buildStep(int step, String label, IconData icon) {
    final isActive = currentStep >= step;
    final isCurrent = currentStep == step;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isActive ? AppTheme.primaryColor : AppTheme.backgroundColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: isCurrent ? AppTheme.primaryColor : AppTheme.borderColor,
                width: isCurrent ? 2 : 1,
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isActive ? Colors.white : AppTheme.textTertiary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
              color: isActive ? AppTheme.primaryColor : AppTheme.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnector(int afterStep) {
    final isActive = currentStep > afterStep;
    return Container(
      width: 40,
      height: 2,
      color: isActive ? AppTheme.primaryColor : AppTheme.borderColor,
    );
  }
}

class _AddressStep extends ConsumerWidget {
  final Address? selectedAddress;
  final void Function(Address) onAddressSelected;

  const _AddressStep({
    required this.selectedAddress,
    required this.onAddressSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final addresses = userAsync.valueOrNull?.addresses ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Delivery Address',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),

          if (addresses.isEmpty)
            _EmptyAddressCard()
          else
            ...addresses.map((address) => _AddressCard(
                  address: address,
                  isSelected: selectedAddress?.id == address.id,
                  onTap: () => onAddressSelected(address),
                )),

          const SizedBox(height: 16),

          // Add New Address Button
          OutlinedButton.icon(
            onPressed: () {
              _showAddAddressDialog(context, ref);
            },
            icon: const Icon(Icons.add),
            label: const Text('Add New Address'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddAddressDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _AddAddressForm(
        onSave: (address) async {
          // Save address to user profile
          final user = ref.read(currentUserProvider).value;
          if (user != null) {
            final updatedAddresses = [...user.addresses, address];
            final updatedUser = user.copyWith(addresses: updatedAddresses);
            await ref.read(firestoreServiceProvider).createOrUpdateUser(updatedUser);
            // Refresh user
            ref.invalidate(currentUserProvider);
          }
          onAddressSelected(address);
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

class _EmptyAddressCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          Icon(
            Icons.location_off_outlined,
            size: 48,
            color: AppTheme.textTertiary,
          ),
          const SizedBox(height: 12),
          Text(
            'No saved addresses',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Add a delivery address to continue',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final Address address;
  final bool isSelected;
  final VoidCallback onTap;

  const _AddressCard({
    required this.address,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppTheme.primaryColor : AppTheme.textTertiary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        address.type.toUpperCase(),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (address.isDefault)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withAlpha(26),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Default',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    address.formattedAddress,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                          height: 1.4,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    address.phone,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddAddressForm extends StatefulWidget {
  final void Function(Address) onSave;

  const _AddAddressForm({required this.onSave});

  @override
  State<_AddAddressForm> createState() => _AddAddressFormState();
}

class _AddAddressFormState extends State<_AddAddressForm> {
  final _formKey = GlobalKey<FormState>();
  String _label = 'Home';
  String _fullName = '';
  String _phone = '';
  String _addressLine1 = '';
  String _addressLine2 = '';
  String _city = '';
  String _state = '';
  String _postalCode = '';
  bool _isDefault = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add New Address',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Label Chips
              Wrap(
                spacing: 8,
                children: ['Home', 'Work', 'Other'].map((label) {
                  final isSelected = _label == label;
                  return ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _label = label),
                    selectedColor: AppTheme.primaryColor,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textPrimary,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Full Name'),
                onSaved: (v) => _fullName = v ?? '',
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Phone Number'),
                keyboardType: TextInputType.phone,
                onSaved: (v) => _phone = v ?? '',
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Address Line 1'),
                onSaved: (v) => _addressLine1 = v ?? '',
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Address Line 2 (Optional)'),
                onSaved: (v) => _addressLine2 = v ?? '',
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(labelText: 'City'),
                      onSaved: (v) => _city = v ?? '',
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(labelText: 'State'),
                      onSaved: (v) => _state = v ?? '',
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Postal Code'),
                keyboardType: TextInputType.number,
                onSaved: (v) => _postalCode = v ?? '',
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              CheckboxListTile(
                value: _isDefault,
                onChanged: (v) => setState(() => _isDefault = v ?? false),
                title: const Text('Set as default address'),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveAddress,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Save Address'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveAddress() {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();

      final address = Address(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _fullName,
        phone: _phone,
        addressLine1: _addressLine1,
        addressLine2: _addressLine2.isEmpty ? null : _addressLine2,
        city: _city,
        state: _state,
        pincode: _postalCode,
        country: 'India',
        isDefault: _isDefault,
        type: _label,
      );

      widget.onSave(address);
    }
  }
}

class _PaymentStep extends ConsumerWidget {
  final String selectedMethod;
  final List<CartItem> cartItems;
  final void Function(String) onMethodSelected;

  const _PaymentStep({
    required this.selectedMethod,
    required this.cartItems,
    required this.onMethodSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if all products support COD
    final allProductsSupportCOD = cartItems.every((item) => item.codAvailable);
    
    final methods = [
      {
        'id': 'razorpay',
        'name': 'Razorpay',
        'description': 'UPI, Cards, Wallets, Net Banking',
        'icon': Icons.payment,
        'enabled': true,
      },
      {
        'id': 'cod',
        'name': 'Cash on Delivery',
        'description': allProductsSupportCOD 
            ? 'Pay when your order arrives'
            : 'Not available for some products',
        'icon': Icons.money,
        'enabled': allProductsSupportCOD,
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Method',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          ...methods.map((method) => _PaymentMethodCard(
                id: method['id'] as String,
                name: method['name'] as String,
                description: method['description'] as String,
                icon: method['icon'] as IconData,
                isSelected: selectedMethod == method['id'],
                enabled: method['enabled'] as bool,
                onTap: (method['enabled'] as bool)
                    ? () => onMethodSelected(method['id'] as String)
                    : null,
              )),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.infoColor.withAlpha(26),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Row(
              children: [
                Icon(Icons.security, color: AppTheme.infoColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your payment information is secure and encrypted.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.infoColor,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final bool isSelected;
  final bool enabled;
  final VoidCallback? onTap;

  const _PaymentMethodCard({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.isSelected,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            border: Border.all(
              color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: isSelected ? AppTheme.primaryColor : AppTheme.textTertiary,
              ),
              const SizedBox(width: 12),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                ),
                child: Icon(icon, color: AppTheme.secondaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckoutSummary extends StatelessWidget {
  final double subtotal;
  final double discount;
  final double shipping;
  final double total;
  final int currentStep;
  final bool canContinue;
  final bool isProcessing;
  final VoidCallback onContinue;
  final VoidCallback? onBack;

  const _CheckoutSummary({
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.total,
    required this.currentStep,
    required this.canContinue,
    required this.isProcessing,
    required this.onContinue,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Price Breakdown
            _buildPriceRow(context, 'Subtotal', subtotal),
            if (discount > 0) ...[
              const SizedBox(height: 8),
              _buildPriceRow(context, 'Discount', -discount, isDiscount: true),
            ],
            const SizedBox(height: 8),
            _buildPriceRow(context, 'Delivery Charge', shipping),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  '₹${total.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (onBack != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onBack,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                if (onBack != null) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: canContinue && !isProcessing ? onContinue : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            currentStep < 2 ? 'Continue' : 'Place Order',
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(BuildContext context, String label, double amount, {bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
        ),
        Text(
          isDiscount ? '-₹${amount.abs().toStringAsFixed(0)}' : '₹${amount.toStringAsFixed(0)}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDiscount ? Colors.green : null,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
