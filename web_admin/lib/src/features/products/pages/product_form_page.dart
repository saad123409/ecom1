/// Product Form Page for Create/Edit
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/config/constants.dart';
import '../../../core/theme/admin_theme.dart';
import '../../../core/widgets/responsive.dart';
import '../models/admin_product.dart';
import '../providers/products_provider.dart';

/// Product form page for creating/editing products
class ProductFormPage extends ConsumerStatefulWidget {
  final String? productId;

  const ProductFormPage({super.key, this.productId});

  bool get isEditing => productId != null;

  @override
  ConsumerState<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends ConsumerState<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _skuController = TextEditingController();
  final _basePriceController = TextEditingController();
  final _salePriceController = TextEditingController();
  final _deliveryChargeController = TextEditingController(text: '50');
  final _stockController = TextEditingController();
  final _weightController = TextEditingController();

  String? _selectedCategoryId;
  bool _isActive = true;
  bool _isFeatured = false;
  bool _codAvailable = true;  // Cash on Delivery availability
  bool _returnEligible = true;  // Return policy
  int _returnDays = 7;  // Return days
  List<String> _existingImages = [];
  List<String> _existingVideos = [];
  final List<PendingUpload> _pendingImages = [];
  final List<PendingUpload> _pendingVideos = [];
  final List<String> _removedImageUrls = [];  // Track removed images for storage cleanup
  // ignore: unused_field
  bool _isLoading = false;
  bool _isSaving = false;
  bool _formPopulated = false;  // Prevent re-populating form after edits

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _loadProduct();
    }
  }

  Future<void> _loadProduct() async {
    setState(() => _isLoading = true);
    // Product will be loaded via provider
    setState(() => _isLoading = false);
  }

  void _populateForm(AdminProduct product) {
    _nameController.text = product.name;
    _descriptionController.text = product.description;
    _skuController.text = product.sku ?? '';
    _basePriceController.text = product.basePrice.toString();
    _salePriceController.text = product.salePrice?.toString() ?? '';
    _deliveryChargeController.text = product.deliveryCharge.toString();
    _stockController.text = product.stock.toString();
    _weightController.text = product.weight?.toString() ?? '';
    _selectedCategoryId = product.categoryId;
    _isActive = product.isActive;
    _isFeatured = product.isFeatured;
    _codAvailable = product.codAvailable;
    _returnEligible = product.returnEligible;
    _returnDays = product.returnDays;
    _existingImages = List.from(product.images);
    _existingVideos = List.from(product.videos);
    _formPopulated = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _skuController.dispose();
    _basePriceController.dispose();
    _salePriceController.dispose();
    _deliveryChargeController.dispose();
    _stockController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Load product if editing
    if (widget.isEditing) {
      final productAsync = ref.watch(productProvider(widget.productId!));
      return productAsync.when(
        data: (product) {
          if (product == null) {
            return const Center(child: Text('Product not found'));
          }
          // Populate form once when product loads
          if (!_formPopulated) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _populateForm(product);
              setState(() {});
            });
          }
          return _buildForm();
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      );
    }

    return _buildForm();
  }

  Widget _buildForm() {
    return Scaffold(
      backgroundColor: AdminTheme.backgroundColor,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(),
            const SizedBox(height: 24),

            // Form content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Responsive.isMobileOrTablet(context)
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildBasicInfoCard(),
                          const SizedBox(height: 24),
                          _buildMediaCard(),
                          const SizedBox(height: 24),
                          _buildStatusCard(),
                          const SizedBox(height: 24),
                          _buildPricingCard(),
                          const SizedBox(height: 24),
                          _buildInventoryCard(),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Main form
                          Expanded(
                            flex: 2,
                            child: Column(
                              children: [
                                _buildBasicInfoCard(),
                                const SizedBox(height: 24),
                                _buildMediaCard(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 24),
                          // Sidebar
                          Expanded(
                            child: Column(
                              children: [
                                _buildStatusCard(),
                                const SizedBox(height: 24),
                                _buildPricingCard(),
                                const SizedBox(height: 24),
                                _buildInventoryCard(),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.go('/products'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isEditing ? 'Edit Product' : 'New Product',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                widget.isEditing
                    ? 'Update product information'
                    : 'Add a new product to your catalog',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AdminTheme.textSecondary,
                    ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => context.go('/products'),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveProduct,
              icon: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(LucideIcons.save, size: 16),
              label: Text(_isSaving ? 'Saving...' : 'Save Product'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBasicInfoCard() {
    final categoriesAsync = ref.watch(categoriesProvider);

    return _buildCard(
      title: 'Basic Information',
      icon: LucideIcons.info,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Product Name *',
              hintText: 'Enter product name',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Product name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description',
              hintText: 'Enter product description',
              border: OutlineInputBorder(),
            ),
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: categoriesAsync.when(
                  data: (categories) => DropdownButtonFormField<String>(
                    initialValue: _selectedCategoryId,
                    decoration: const InputDecoration(
                      labelText: 'Category *',
                      border: OutlineInputBorder(),
                    ),
                    items: categories.map((c) {
                      return DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedCategoryId = value);
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a category';
                      }
                      return null;
                    },
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const Text('Error loading categories'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _skuController,
                  decoration: const InputDecoration(
                    labelText: 'SKU',
                    hintText: 'e.g., PROD-001',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMediaCard() {
    return _buildCard(
      title: 'Media',
      icon: LucideIcons.image,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Images section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Images',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              TextButton.icon(
                onPressed: _pickImages,
                icon: const Icon(LucideIcons.plus, size: 16),
                label: const Text('Add Images'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildImageGrid(),

          const SizedBox(height: 24),

          // Videos section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Videos',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              TextButton.icon(
                onPressed: _pickVideos,
                icon: const Icon(LucideIcons.plus, size: 16),
                label: const Text('Add Videos'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildVideoList(),
        ],
      ),
    );
  }

  Widget _buildImageGrid() {
    final allImages = [
      ..._existingImages.map((url) => _ImageItem(url: url, isExisting: true)),
      ..._pendingImages.map((p) => _ImageItem(pending: p, isExisting: false)),
    ];

    if (allImages.isEmpty) {
      return Container(
        height: 120,
        decoration: BoxDecoration(
          color: AdminTheme.backgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AdminTheme.borderColor,
            style: BorderStyle.solid,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                LucideIcons.imagePlus,
                size: 32,
                color: AdminTheme.textMuted,
              ),
              SizedBox(height: 8),
              Text(
                'No images added',
                style: TextStyle(color: AdminTheme.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: allImages.length,
      itemBuilder: (context, index) {
        final item = allImages[index];
        return _buildImageTile(item, index);
      },
    );
  }

  Widget _buildImageTile(_ImageItem item, int index) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AdminTheme.borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: item.isExisting
              ? Image.network(
                  item.url!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    );
                  },
                  errorBuilder: (_, error, ___) {
                    debugPrint('Image load error: $error for URL: ${item.url}');
                    return const Center(
                      child: Icon(LucideIcons.imageOff),
                    );
                  },
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(
                      item.pending!.bytes,
                      fit: BoxFit.cover,
                    ),
                    if (item.pending!.progress < 1)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black45,
                          child: Center(
                            child: CircularProgressIndicator(
                              value: item.pending!.progress,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: Semantics(
            button: true,
            label: 'Remove image ${index + 1}',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _removeImage(item, index),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.red.shade600,
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    LucideIcons.x,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
           ),
          ),
        ),
        if (index == 0)
          Positioned(
            bottom: 4,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AdminTheme.primaryColor,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Main',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVideoList() {
    final allVideos = [
      ..._existingVideos.map((url) => _VideoItem(url: url, isExisting: true)),
      ..._pendingVideos.map((p) => _VideoItem(pending: p, isExisting: false)),
    ];

    if (allVideos.isEmpty) {
      return Container(
        height: 80,
        decoration: BoxDecoration(
          color: AdminTheme.backgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AdminTheme.borderColor),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                LucideIcons.video,
                size: 24,
                color: AdminTheme.textMuted,
              ),
              SizedBox(height: 4),
              Text(
                'No videos added',
                style: TextStyle(color: AdminTheme.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: allVideos.asMap().entries.map((entry) {
        final item = entry.value;
        final index = entry.key;
        return _buildVideoTile(item, index);
      }).toList(),
    );
  }

  Widget _buildVideoTile(_VideoItem item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdminTheme.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminTheme.borderColor),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.video, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.isExisting
                      ? 'Video ${index + 1}'
                      : item.pending!.fileName,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                if (!item.isExisting && item.pending!.progress < 1)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: LinearProgressIndicator(
                      value: item.pending!.progress,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(LucideIcons.trash2, size: 16),
            onPressed: () => _removeVideo(item, index),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return _buildCard(
      title: 'Status',
      icon: LucideIcons.toggleLeft,
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Active'),
            subtitle: const Text('Product is visible to customers'),
            value: _isActive,
            onChanged: (value) => setState(() => _isActive = value),
            contentPadding: EdgeInsets.zero,
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Featured'),
            subtitle: const Text('Show in featured section'),
            value: _isFeatured,
            onChanged: (value) => setState(() => _isFeatured = value),
            contentPadding: EdgeInsets.zero,
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Cash on Delivery'),
            subtitle: const Text('Allow COD for this product'),
            value: _codAvailable,
            onChanged: (value) => setState(() => _codAvailable = value),
            contentPadding: EdgeInsets.zero,
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Return Policy'),
            subtitle: Text(_returnEligible 
                ? 'Returns accepted (damaged/wrong product)' 
                : 'This product is not eligible for returns'),
            value: _returnEligible,
            onChanged: (value) => setState(() => _returnEligible = value),
            contentPadding: EdgeInsets.zero,
            activeThumbColor: Colors.green,
          ),
          if (_returnEligible) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Row(
                children: [
                  Icon(LucideIcons.calendarDays, size: 18, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  const Text('Return Window:', style: TextStyle(fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [1, 2, 3, 4, 5, 6, 7].map((day) => ChoiceChip(
                label: Text('$day ${day == 1 ? "day" : "days"}'),
                selected: _returnDays == day,
                onSelected: (selected) {
                  if (selected) setState(() => _returnDays = day);
                },
                selectedColor: Colors.green.shade100,
                labelStyle: TextStyle(
                  color: _returnDays == day ? Colors.green.shade800 : null,
                  fontWeight: _returnDays == day ? FontWeight.bold : null,
                  fontSize: 13,
                ),
                visualDensity: VisualDensity.compact,
              )).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPricingCard() {
    return _buildCard(
      title: 'Pricing',
      icon: LucideIcons.dollarSign,
      child: Column(
        children: [
          TextFormField(
            controller: _basePriceController,
            decoration: const InputDecoration(
              labelText: 'Base Price *',
              prefixText: '₹ ',
              border: OutlineInputBorder(),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Base price is required';
              }
              if (double.tryParse(value) == null) {
                return 'Enter a valid price';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _salePriceController,
            decoration: const InputDecoration(
              labelText: 'Sale Price',
              prefixText: '₹ ',
              border: OutlineInputBorder(),
              helperText: 'Leave empty if not on sale',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _deliveryChargeController,
            decoration: const InputDecoration(
              labelText: 'Delivery Charge *',
              prefixText: '₹ ',
              border: OutlineInputBorder(),
              helperText: 'Shipping cost for this product',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Delivery charge is required';
              }
              if (double.tryParse(value) == null) {
                return 'Enter a valid amount';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryCard() {
    return _buildCard(
      title: 'Inventory',
      icon: LucideIcons.warehouse,
      child: Column(
        children: [
          TextFormField(
            controller: _stockController,
            decoration: const InputDecoration(
              labelText: 'Stock Quantity *',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Stock quantity is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _weightController,
            decoration: const InputDecoration(
              labelText: 'Weight (kg)',
              border: OutlineInputBorder(),
              helperText: 'Used for shipping calculations',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AdminTheme.textSecondary),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Future<void> _pickImages() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
        withData: true,
      );

      if (result != null) {
        for (final file in result.files) {
          if (file.bytes != null) {
            if (file.size > AppConstants.maxImageSize) {
              _showError('Image ${file.name} exceeds 5MB limit');
              continue;
            }
            setState(() {
              _pendingImages.add(PendingUpload(
                bytes: file.bytes!,
                fileName: file.name,
              ));
            });
          }
        }
      }
    } catch (e) {
      _showError('Failed to pick images: $e');
    }
  }

  Future<void> _pickVideos() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: true,
        withData: true,
      );

      if (result != null) {
        for (final file in result.files) {
          if (file.bytes != null) {
            if (file.size > AppConstants.maxVideoSize) {
              _showError('Video ${file.name} exceeds 100MB limit');
              continue;
            }
            setState(() {
              _pendingVideos.add(PendingUpload(
                bytes: file.bytes!,
                fileName: file.name,
              ));
            });
          }
        }
      }
    } catch (e) {
      _showError('Failed to pick videos: $e');
    }
  }

  void _removeImage(_ImageItem item, int index) {
    setState(() {
      if (item.isExisting) {
        _removedImageUrls.add(item.url!);
        _existingImages.remove(item.url);
      } else {
        _pendingImages.remove(item.pending);
      }
    });
  }

  void _removeVideo(_VideoItem item, int index) {
    setState(() {
      if (item.isExisting) {
        _existingVideos.remove(item.url);
      } else {
        _pendingVideos.remove(item.pending);
      }
    });
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final service = ref.read(productsServiceProvider);
      
      // For new products, generate ID first so images can be uploaded to correct path
      String productId;
      if (widget.isEditing) {
        productId = widget.productId!;
      } else {
        // Generate a new document ID
        productId = FirebaseFirestore.instance
            .collection(AppConstants.productsCollection)
            .doc()
            .id;
      }

      // Upload pending images
      final uploadedImages = <String>[];
      for (var i = 0; i < _pendingImages.length; i++) {
        final pending = _pendingImages[i];
        final url = await service.uploadImage(
          productId,
          pending.bytes,
          pending.fileName,
          onProgress: (progress) {
            setState(() {
              _pendingImages[i] = pending.copyWith(progress: progress);
            });
          },
        );
        uploadedImages.add(url);
      }

      // Upload pending videos
      final uploadedVideos = <String>[];
      for (var i = 0; i < _pendingVideos.length; i++) {
        final pending = _pendingVideos[i];
        final url = await service.uploadVideo(
          productId,
          pending.bytes,
          pending.fileName,
          onProgress: (progress) {
            setState(() {
              _pendingVideos[i] = pending.copyWith(progress: progress);
            });
          },
        );
        uploadedVideos.add(url);
      }

      final product = AdminProduct(
        id: productId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        categoryId: _selectedCategoryId ?? '',
        sku: _skuController.text.trim().isEmpty
            ? null
            : _skuController.text.trim(),
        basePrice: double.parse(_basePriceController.text),
        salePrice: _salePriceController.text.isEmpty
            ? null
            : double.parse(_salePriceController.text),
        deliveryCharge: double.parse(_deliveryChargeController.text),
        stock: int.parse(_stockController.text),
        weight: _weightController.text.isEmpty
            ? null
            : double.parse(_weightController.text),
        images: [..._existingImages, ...uploadedImages],
        videos: [..._existingVideos, ...uploadedVideos],
        isActive: _isActive,
        isFeatured: _isFeatured,
        codAvailable: _codAvailable,
        returnEligible: _returnEligible,
        returnDays: _returnDays,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Debug: Print what we're saving
      debugPrint('📸 Saving product with ${product.images.length} images:');
      for (var img in product.images) {
        debugPrint('   - $img');
      }

      if (widget.isEditing) {
        await service.updateProduct(product);
        // Delete removed images from storage
        for (final url in _removedImageUrls) {
          try {
            await FirebaseStorage.instance.refFromURL(url).delete();
            debugPrint('🗑️ Deleted from storage: $url');
          } catch (e) {
            debugPrint('⚠️ Failed to delete from storage: $e');
          }
        }
      } else {
        await service.createProductWithId(productId, product);
      }

      // Invalidate provider to force refresh
      ref.invalidate(productsProvider);
      if (widget.isEditing) {
        ref.invalidate(productProvider(widget.productId!));
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditing
                  ? 'Product updated successfully'
                  : 'Product created successfully',
            ),
          ),
        );
        context.go('/products');
      }
    } catch (e) {
      _showError('Failed to save product: $e');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AdminTheme.errorColor,
      ),
    );
  }
}

/// Pending upload item
class PendingUpload {
  final Uint8List bytes;
  final String fileName;
  final double progress;

  PendingUpload({
    required this.bytes,
    required this.fileName,
    this.progress = 0,
  });

  PendingUpload copyWith({double? progress}) {
    return PendingUpload(
      bytes: bytes,
      fileName: fileName,
      progress: progress ?? this.progress,
    );
  }
}

/// Image item for grid
class _ImageItem {
  final String? url;
  final PendingUpload? pending;
  final bool isExisting;

  _ImageItem({this.url, this.pending, required this.isExisting});
}

/// Video item for list
class _VideoItem {
  final String? url;
  final PendingUpload? pending;
  final bool isExisting;

  _VideoItem({this.url, this.pending, required this.isExisting});
}
