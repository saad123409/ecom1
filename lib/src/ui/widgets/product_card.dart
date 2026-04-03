/// Product Card Widget - Apple-like clean design
library;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_theme.dart';
import '../../core/router/app_router.dart';
import '../../models/models.dart';
import '../../state/state.dart';

/// Apple-like product card with clean design
class ProductCard extends ConsumerWidget {
  final Product product;
  final bool showAddToCart;
  final VoidCallback? onTap;
  final String? heroTagSuffix; // To make hero tags unique across different pages

  const ProductCard({
    super.key,
    required this.product,
    this.showAddToCart = true,
    this.onTap,
    this.heroTagSuffix,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isInCart = ref.watch(isProductInCartProvider(product.id));
    // Create unique hero tag to avoid duplicates
    final heroTag = heroTagSuffix != null 
        ? 'product_${product.id}_$heroTagSuffix' 
        : 'product_${product.id}';

    return GestureDetector(
      onTap: onTap ?? () {
        AppRouter.navigateTo(
          context,
          AppRouter.productDetail,
          arguments: product.id,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          boxShadow: AppTheme.cardShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Product Image
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                children: [
                  // Image
                  Hero(
                    tag: heroTag,
                    child: product.primaryImage != null
                        ? CachedNetworkImage(
                            imageUrl: product.primaryImage!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            placeholder: (context, url) => _buildShimmer(),
                            errorWidget: (context, url, error) =>
                                _buildPlaceholder(),
                          )
                        : _buildPlaceholder(),
                  ),

                  // Discount badge
                  if (product.discountPercentage != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.errorColor,
                          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                        ),
                        child: Text(
                          '${product.discountPercentage}% OFF',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                  // Wishlist button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _WishlistButton(productId: product.id),
                  ),

                  // Out of stock overlay
                  if (!product.isInStock)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black45,
                        alignment: Alignment.center,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                          ),
                          child: const Text(
                            'Out of Stock',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Video indicator
                  if (product.hasVideo)
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                        ),
                        child: const Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Product Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          height: 1.2,
                          fontSize: 13,
                        ),
                  ),

                  const SizedBox(height: 2),

                  // Rating - hidden for now
                  // if (product.rating != null && product.rating! > 0)
                  //   Row(
                  //     children: [
                  //       Icon(
                  //         Icons.star,
                  //         size: 12,
                  //         color: Colors.amber.shade600,
                  //       ),
                  //       const SizedBox(width: 2),
                  //       Text(
                  //         product.rating!.toStringAsFixed(1),
                  //         style: Theme.of(context).textTheme.labelSmall,
                  //       ),
                  //     ],
                  //   ),

                  const SizedBox(height: 4),

                  // Price
                  Row(
                    children: [
                      Text(
                        '₹${product.price.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (product.mrp != null && product.mrp! > product.price) ...[
                        const SizedBox(width: 4),
                        Text(
                          '₹${product.mrp!.toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: AppTheme.textTertiary,
                              fontSize: 11,
                            ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade100,
      child: Container(color: Colors.white),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppTheme.backgroundColor,
      child: const Icon(
        Icons.image_outlined,
        size: 48,
        color: AppTheme.textTertiary,
      ),
    );
  }
}

/// Add to cart button widget
class _AddToCartButton extends ConsumerWidget {
  final Product product;
  final bool isInCart;

  const _AddToCartButton({
    required this.product,
    required this.isInCart,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isInCart) {
      return OutlinedButton.icon(
        onPressed: () {
          AppRouter.navigateTo(context, AppRouter.cart);
        },
        icon: const Icon(Icons.check, size: 16),
        label: const Text('In Cart'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 8),
          textStyle: const TextStyle(fontSize: 12),
        ),
      );
    }

    return ElevatedButton.icon(
      onPressed: () {
        ref.read(cartProvider.notifier).addProduct(product);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${product.title} added to cart'),
            duration: const Duration(seconds: 2),
            action: SnackBarAction(
              label: 'VIEW CART',
              onPressed: () {
                AppRouter.navigateTo(context, AppRouter.cart);
              },
            ),
          ),
        );
      },
      icon: const Icon(Icons.add_shopping_cart, size: 16),
      label: const Text('Add to Cart'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 8),
        textStyle: const TextStyle(fontSize: 12),
      ),
    );
  }
}

/// Shimmer loading placeholder for product card
class ProductCardShimmer extends StatelessWidget {
  const ProductCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade100,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Container(color: Colors.white),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 14,
                    width: 80,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 20,
                    width: 60,
                    color: Colors.white,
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

/// Wishlist button widget
class _WishlistButton extends ConsumerWidget {
  final String productId;

  const _WishlistButton({required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isInWishlist = ref.watch(isInWishlistProvider(productId));

    return GestureDetector(
      onTap: () {
        ref.read(wishlistProvider.notifier).toggle(productId);
        
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isInWishlist ? 'Removed from wishlist' : 'Added to wishlist',
            ),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(
          isInWishlist ? Icons.favorite : Icons.favorite_outline,
          color: isInWishlist ? AppTheme.errorColor : AppTheme.textSecondary,
          size: 18,
        ),
      ),
    );
  }
}
