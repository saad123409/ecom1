/// Sticky Add to Cart Button Widget
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/router/app_router.dart';
import '../../models/models.dart';
import '../../state/state.dart';

/// Sticky bottom bar with Add to Cart and Buy Now buttons
class StickyAddToCartButton extends ConsumerWidget {
  final Product product;
  final ProductVariant? selectedVariant;
  final int quantity;

  const StickyAddToCartButton({
    super.key,
    required this.product,
    this.selectedVariant,
    this.quantity = 1,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isInCart = ref.watch(isProductInCartProvider(product.id));
    final isInStock = product.isInStock;

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Price info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (product.mrp != null && product.mrp! > product.price)
                  Text(
                    '₹${product.mrp!.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: AppTheme.textTertiary,
                        ),
                  ),
                Text(
                  '₹${_getEffectivePrice().toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                ),
                if (product.discountPercentage != null)
                  Text(
                    '${product.discountPercentage}% OFF',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppTheme.successColor,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Action buttons
          if (!isInStock)
            _OutOfStockButton()
          else if (isInCart)
            _GoToCartButton()
          else
            _AddToCartButtons(
              product: product,
              selectedVariant: selectedVariant,
              quantity: quantity,
            ),
        ],
      ),
    );
  }

  double _getEffectivePrice() {
    if (selectedVariant?.priceModifier != null) {
      return product.price + selectedVariant!.priceModifier!;
    }
    return product.price;
  }
}

class _OutOfStockButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
      ),
      child: Text(
        'Out of Stock',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _GoToCartButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        AppRouter.navigateTo(context, AppRouter.cart);
      },
      icon: const Icon(Icons.shopping_cart),
      label: const Text('Go to Cart'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }
}

class _AddToCartButtons extends ConsumerWidget {
  final Product product;
  final ProductVariant? selectedVariant;
  final int quantity;

  const _AddToCartButtons({
    required this.product,
    this.selectedVariant,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        // Add to Cart button
        OutlinedButton(
          onPressed: () => _addToCart(context, ref),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
          child: const Icon(Icons.add_shopping_cart),
        ),

        const SizedBox(width: 12),

        // Buy Now button
        ElevatedButton(
          onPressed: () => _buyNow(context, ref),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
          child: const Text('Buy Now'),
        ),
      ],
    );
  }

  void _addToCart(BuildContext context, WidgetRef ref) {
    ref.read(cartProvider.notifier).addProduct(
          product,
          quantity: quantity,
          variant: selectedVariant,
        );

    // Store navigator before showing snackbar
    final navigator = Navigator.of(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.title} added to cart'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'VIEW CART',
          onPressed: () {
            navigator.pushNamed(AppRouter.cart);
          },
        ),
      ),
    );
  }

  void _buyNow(BuildContext context, WidgetRef ref) {
    // Clear cart and add only this product
    ref.read(cartProvider.notifier).clearCart();
    ref.read(cartProvider.notifier).addProduct(
          product,
          quantity: quantity,
          variant: selectedVariant,
        );

    // Navigate to checkout
    AppRouter.navigateTo(context, AppRouter.checkout);
  }
}

/// Floating Add to Cart Button (alternative style)
class FloatingAddToCartButton extends ConsumerWidget {
  final Product product;
  final ProductVariant? selectedVariant;

  const FloatingAddToCartButton({
    super.key,
    required this.product,
    this.selectedVariant,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isInCart = ref.watch(isProductInCartProvider(product.id));

    if (!product.isInStock) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton.extended(
      onPressed: () {
        if (isInCart) {
          AppRouter.navigateTo(context, AppRouter.cart);
        } else {
          ref.read(cartProvider.notifier).addProduct(
                product,
                variant: selectedVariant,
              );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${product.title} added to cart'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      backgroundColor: isInCart ? AppTheme.successColor : AppTheme.primaryColor,
      icon: Icon(isInCart ? Icons.shopping_cart : Icons.add_shopping_cart),
      label: Text(isInCart ? 'View Cart' : 'Add to Cart'),
    );
  }
}

/// Mini cart indicator for app bar
class CartIndicator extends ConsumerWidget {
  final VoidCallback? onTap;
  final Color? iconColor;

  const CartIndicator({
    super.key,
    this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemCount = ref.watch(cartItemCountProvider);

    return IconButton(
      onPressed: onTap ?? () => AppRouter.navigateTo(context, AppRouter.cart),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            color: iconColor,
          ),
          if (itemCount > 0)
            Positioned(
              right: -6,
              top: -6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppTheme.errorColor,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                child: Text(
                  itemCount > 9 ? '9+' : itemCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
