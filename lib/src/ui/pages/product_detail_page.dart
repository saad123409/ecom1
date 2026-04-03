/// Product Detail Page - Full product view with video, images, variants, and add to cart
library;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart' as carousel;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_theme.dart';
import '../../core/router/app_router.dart';
import '../../models/models.dart';
import '../../state/state.dart';
import '../widgets/widgets.dart';

/// Product detail page with video autoplay, image carousel, variants, and sticky CTA
class ProductDetailPage extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailPage({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  int _currentImageIndex = 0;
  String? _selectedVariantId;
  int _quantity = 1;
  final carousel.CarouselSliderController _carouselController = carousel.CarouselSliderController();

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.productId));

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: productAsync.when(
        data: (product) {
          if (product == null) {
            return _NotFoundState();
          }
          return _buildContent(product);
        },
        loading: () => _LoadingState(),
        error: (e, __) => _ErrorState(error: e.toString()),
      ),
    );
  }

  Widget _buildContent(Product product) {
    final selectedVariant = product.variants.isNotEmpty
        ? product.variants.firstWhere(
            (v) => v.id == _selectedVariantId,
            orElse: () => product.variants.first,
          )
        : null;

    final effectivePrice = selectedVariant?.price ?? product.effectivePrice;
    final originalPrice = selectedVariant?.price ?? product.price;

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            // Image/Video Carousel with App Bar
            _MediaSliver(
              product: product,
              currentIndex: _currentImageIndex,
              carouselController: _carouselController,
              onIndexChanged: (i) => setState(() => _currentImageIndex = i),
            ),

            // Product Info
            SliverToBoxAdapter(
              child: _ProductInfo(
                product: product,
                selectedVariant: selectedVariant,
                effectivePrice: effectivePrice,
                originalPrice: originalPrice,
              ),
            ),

            // Variants
            if (product.variants.isNotEmpty)
              SliverToBoxAdapter(
                child: _VariantSelector(
                  variants: product.variants,
                  selectedId: _selectedVariantId ?? product.variants.first.id,
                  onSelected: (id) => setState(() => _selectedVariantId = id),
                ),
              ),

            // Quantity
            SliverToBoxAdapter(
              child: _QuantitySection(
                quantity: _quantity,
                maxQuantity: selectedVariant?.stock ?? product.stock,
                onChanged: (q) => setState(() => _quantity = q),
              ),
            ),

            // Description
            SliverToBoxAdapter(
              child: _DescriptionSection(product: product),
            ),

            // Attributes
            if (product.attributes.isNotEmpty)
              SliverToBoxAdapter(
                child: _AttributesSection(attributes: product.attributes),
              ),

            // Reviews Summary - hidden for now
            // SliverToBoxAdapter(
            //   child: _ReviewsSection(product: product),
            // ),

            // Return Policy
            SliverToBoxAdapter(
              child: _ReturnPolicySection(product: product),
            ),

            // Similar Products
            SliverToBoxAdapter(
              child: _SimilarProductsSection(
                categoryId: product.categoryId,
                currentProductId: product.id,
              ),
            ),

            // Bottom padding for sticky button
            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),

        // Sticky Add to Cart Button
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: StickyAddToCartButton(
            product: product,
            selectedVariant: selectedVariant,
            quantity: _quantity,
          ),
        ),
      ],
    );
  }

  void _addToCart(Product product, ProductVariant? variant) {
    ref.read(cartProvider.notifier).addProduct(
          product,
          quantity: _quantity,
          variant: variant,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'View Cart',
          onPressed: () => AppRouter.navigateTo(context, AppRouter.cart),
        ),
      ),
    );
  }

  void _buyNow(Product product, ProductVariant? variant) {
    ref.read(cartProvider.notifier).addProduct(
          product,
          quantity: _quantity,
          variant: variant,
        );
    AppRouter.navigateTo(context, AppRouter.checkout);
  }
}

class _MediaSliver extends StatelessWidget {
  final Product product;
  final int currentIndex;
  final carousel.CarouselSliderController carouselController;
  final void Function(int) onIndexChanged;

  const _MediaSliver({
    required this.product,
    required this.currentIndex,
    required this.carouselController,
    required this.onIndexChanged,
  });

  @override
  Widget build(BuildContext context) {
    final mediaUrls = [
      if (product.videoUrl != null) product.videoUrl!,
      ...product.images,
    ];

    return SliverAppBar(
      expandedHeight: MediaQuery.of(context).size.height * 0.5,
      pinned: true,
      backgroundColor: AppTheme.surfaceColor,
      leading: _BackButton(),
      actions: [
        IconButton(
          icon: const Icon(Icons.share_outlined),
          onPressed: () {
            // TODO: Share product
          },
        ),
        _WishlistIconButton(productId: product.id),
        const CartIndicator(),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Media Carousel
            carousel.CarouselSlider.builder(
              carouselController: carouselController,
              itemCount: mediaUrls.length,
              options: carousel.CarouselOptions(
                height: double.infinity,
                viewportFraction: 1,
                onPageChanged: (index, _) => onIndexChanged(index),
              ),
              itemBuilder: (context, index, realIndex) {
                final url = mediaUrls[index];
                final isVideo = url == product.videoUrl;

                if (isVideo) {
                  return VideoThumbnailPlayer(
                    videoUrl: url,
                    thumbnailUrl: product.images.isNotEmpty ? product.images.first : null,
                    autoPlay: true,
                    showControls: true,
                  );
                }

                return CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: AppTheme.backgroundColor,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: AppTheme.backgroundColor,
                    child: const Icon(Icons.image, size: 48),
                  ),
                );
              },
            ),

            // Page Indicator
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  mediaUrls.length,
                  (index) => Container(
                    width: currentIndex == index ? 24 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: currentIndex == index
                          ? AppTheme.primaryColor
                          : Colors.white.withAlpha(128),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),

            // Discount Badge
            if (product.discountPercentage != null)
              Positioned(
                top: 100,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  ),
                  child: Text(
                    '${product.discountPercentage!.toInt()}% OFF',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(230),
        shape: BoxShape.circle,
        boxShadow: AppTheme.cardShadow,
      ),
      child: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  final Product product;
  final ProductVariant? selectedVariant;
  final double effectivePrice;
  final double originalPrice;

  const _ProductInfo({
    required this.product,
    required this.selectedVariant,
    required this.effectivePrice,
    required this.originalPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusXL),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withAlpha(51),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                ),
                child: Text(
                  product.categoryId.toUpperCase(),
                  style: TextStyle(
                    color: AppTheme.secondaryColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Product Name
          Text(
            product.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),

          const SizedBox(height: 12),

          // Price
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${effectivePrice.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (product.discountPercentage != null) ...[
                const SizedBox(width: 8),
                Text(
                  '₹${originalPrice.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textTertiary,
                        decoration: TextDecoration.lineThrough,
                      ),
                ),
              ],
            ],
          ),

          // Stock Status
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                product.stock > 0 ? Icons.check_circle : Icons.cancel,
                size: 16,
                color: product.stock > 0 ? AppTheme.successColor : AppTheme.errorColor,
              ),
              const SizedBox(width: 6),
              Text(
                product.stock > 0
                    ? (product.stock < 10 ? 'Only ${product.stock} left!' : 'In Stock')
                    : 'Out of Stock',
                style: TextStyle(
                  color: product.stock > 0
                      ? (product.stock < 10 ? AppTheme.warningColor : AppTheme.successColor)
                      : AppTheme.errorColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VariantSelector extends StatelessWidget {
  final List<ProductVariant> variants;
  final String selectedId;
  final void Function(String) onSelected;

  const _VariantSelector({
    required this.variants,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: AppTheme.surfaceColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Variant',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: variants.map((variant) {
              final isSelected = variant.id == selectedId;
              return GestureDetector(
                onTap: () => onSelected(variant.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    border: Border.all(
                      color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        variant.name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '₹${(variant.price ?? 0).toStringAsFixed(0)}',
                        style: TextStyle(
                          color: isSelected ? Colors.white70 : AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _QuantitySection extends StatelessWidget {
  final int quantity;
  final int maxQuantity;
  final void Function(int) onChanged;

  const _QuantitySection({
    required this.quantity,
    required this.maxQuantity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: AppTheme.surfaceColor,
      child: Row(
        children: [
          Text(
            'Quantity',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const Spacer(),
          QuantitySelector(
            quantity: quantity,
            maxQuantity: maxQuantity,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _DescriptionSection extends StatelessWidget {
  final Product product;

  const _DescriptionSection({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(20),
      color: AppTheme.surfaceColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            product.description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.6,
                ),
          ),
        ],
      ),
    );
  }
}

class _AttributesSection extends StatelessWidget {
  final List<ProductAttribute> attributes;

  const _AttributesSection({required this.attributes});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(20),
      color: AppTheme.surfaceColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Specifications',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          ...attributes.map((attr) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(
                        attr.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        attr.value,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _ReturnPolicySection extends StatelessWidget {
  final Product product;

  const _ReturnPolicySection({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(20),
      color: AppTheme.surfaceColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                product.returnEligible ? Icons.verified_user : Icons.info_outline,
                color: product.returnEligible ? Colors.green : Colors.amber.shade700,
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                'Return Policy',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              if (product.returnEligible) ...[
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Text(
                    '${product.returnDays} ${product.returnDays == 1 ? "Day" : "Days"} Return',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          if (product.returnEligible) ...[
            _buildPolicyItem(
              context,
              icon: Icons.check_circle_outline,
              color: Colors.green,
              text: 'This product is eligible for returns within ${product.returnDays} ${product.returnDays == 1 ? "day" : "days"} of delivery',
            ),
            const SizedBox(height: 10),
            _buildPolicyItem(
              context,
              icon: Icons.broken_image_outlined,
              color: Colors.orange,
              text: 'Returns accepted only for damaged or defective products',
            ),
            const SizedBox(height: 10),
            _buildPolicyItem(
              context,
              icon: Icons.swap_horiz,
              color: Colors.orange,
              text: 'Wrong product received? We\'ll replace it at no extra cost',
            ),
            const SizedBox(height: 10),
            _buildPolicyItem(
              context,
              icon: Icons.assignment_turned_in_outlined,
              color: Colors.blue,
              text: 'All returns are verified by our team before processing',
            ),
            const SizedBox(height: 10),
            _buildPolicyItem(
              context,
              icon: Icons.info_outline,
              color: AppTheme.textTertiary,
              text: 'Products must be in original condition with tags & packaging intact',
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.amber.shade700, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Not Eligible for Returns',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.amber.shade800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'This product cannot be returned or exchanged. Please review carefully before purchasing.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.amber.shade700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPolicyItem(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
          ),
        ),
      ],
    );
  }
}

class _ReviewsSection extends StatelessWidget {
  final Product product;

  const _ReviewsSection({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(20),
      color: AppTheme.surfaceColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Reviews',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              TextButton(
                onPressed: () {
                  // TODO: Navigate to reviews
                },
                child: const Text('See All'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      (product.rating ?? 0).toStringAsFixed(1),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (i) {
                        return Icon(
                          i < (product.rating ?? 0).floor() ? Icons.star : Icons.star_outline,
                          color: Colors.amber,
                          size: 12,
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${product.reviewCount} reviews',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Customers love the quality and craftsmanship',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SimilarProductsSection extends ConsumerWidget {
  final String categoryId;
  final String currentProductId;

  const _SimilarProductsSection({
    required this.categoryId,
    required this.currentProductId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);

    return productsAsync.when(
      data: (products) {
        final similar = products
            .where((p) => p.categoryId == categoryId && p.id != currentProductId)
            .take(6)
            .toList();

        if (similar.isEmpty) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(20),
          color: AppTheme.surfaceColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Similar Products',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 260,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: similar.length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 160,
                      margin: const EdgeInsets.only(right: 12),
                      child: ProductCard(
                        product: similar[index],
                        heroTagSuffix: 'similar_$index',
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _LoadingState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Shimmer.fromColors(
            baseColor: Colors.grey.shade200,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.5,
              color: Colors.white,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(5, (index) {
                return Shimmer.fromColors(
                  baseColor: Colors.grey.shade200,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    height: 20,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotFoundState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Not Found'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 80,
              color: AppTheme.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Product not found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String error;

  const _ErrorState({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppTheme.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wishlist icon button for app bar
class _WishlistIconButton extends ConsumerWidget {
  final String productId;

  const _WishlistIconButton({required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isInWishlist = ref.watch(isInWishlistProvider(productId));

    return IconButton(
      icon: Icon(
        isInWishlist ? Icons.favorite : Icons.favorite_outline,
        color: isInWishlist ? AppTheme.errorColor : null,
      ),
      onPressed: () {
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
    );
  }
}
