/// Products List Page with DataTable
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/admin_theme.dart';
import '../../../core/widgets/responsive.dart';
import '../models/admin_product.dart';
import '../providers/products_provider.dart';

/// Products list page
class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final _searchController = TextEditingController();
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final filter = ref.watch(productFilterProvider);
    final selectedProducts = ref.watch(selectedProductsProvider);
    final statsAsync = ref.watch(productStatsProvider);

    return Scaffold(
      backgroundColor: AdminTheme.backgroundColor,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(context, selectedProducts),
          const SizedBox(height: 16),

          // Stats cards
          statsAsync.when(
            data: (stats) => _buildStatsCards(stats),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),

          // Search and filters
          _buildSearchAndFilters(filter),

          if (_showFilters) ...[
            const SizedBox(height: 16),
            _buildAdvancedFilters(filter),
          ],

          const SizedBox(height: 16),

          // Products table
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AdminTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AdminTheme.borderColor),
              ),
              child: productsAsync.when(
                data: (products) => _buildProductsTable(products),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text('Error loading products: $error'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Set<String> selectedProducts) {
    final titleColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Products',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Manage your product catalog',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AdminTheme.textSecondary,
              ),
        ),
      ],
    );

    final moreMenu = PopupMenuButton<String>(
      icon: const Icon(LucideIcons.moreVertical),
      tooltip: 'Actions',
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      offset: const Offset(0, 40),
      itemBuilder: (context) => [
        if (selectedProducts.isNotEmpty)
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                const Icon(LucideIcons.trash2, size: 18, color: AdminTheme.errorColor),
                const SizedBox(width: 12),
                Text('Delete ${selectedProducts.length} selected',
                    style: const TextStyle(color: AdminTheme.errorColor)),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'import',
          child: Row(
            children: [
              Icon(LucideIcons.upload, size: 18),
              SizedBox(width: 12),
              Text('Import CSV'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'export',
          child: Row(
            children: [
              Icon(LucideIcons.download, size: 18),
              SizedBox(width: 12),
              Text('Export CSV'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'add',
          child: Row(
            children: [
              Icon(LucideIcons.plus, size: 18),
              SizedBox(width: 12),
              Text('Add Product'),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'delete':
            _showBulkDeleteDialog(selectedProducts);
          case 'import':
            _importProducts();
          case 'export':
            _exportProducts();
          case 'add':
            context.go('/products/create');
        }
      },
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: titleColumn),
        if (selectedProducts.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              '${selectedProducts.length} selected',
              style: const TextStyle(color: AdminTheme.textSecondary, fontSize: 13),
            ),
          ),
        moreMenu,
      ],
    );
  }

  Widget _buildStatsCards(ProductStats stats) {
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);

    final cards = [
      _buildStatCard('Total', stats.total, LucideIcons.package),
      _buildStatCard('Active', stats.active, LucideIcons.checkCircle,
          color: AdminTheme.successColor),
      _buildStatCard('Low Stock', stats.lowStock, LucideIcons.alertTriangle,
          color: AdminTheme.warningColor),
      _buildStatCard('Out of Stock', stats.outOfStock, LucideIcons.xCircle,
          color: AdminTheme.errorColor),
      _buildStatCard('Featured', stats.featured, LucideIcons.star,
          color: AdminTheme.primaryColor),
    ];

    if (isMobile || isTablet) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final columns = isMobile ? 2 : 3;
          final spacing = 12.0;
          final cardWidth =
              (constraints.maxWidth - (columns - 1) * spacing) / columns;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: cards
                .map((card) => SizedBox(width: cardWidth, child: card))
                .toList(),
          );
        },
      );
    }

    return Row(
      children: cards
          .expand((card) => [Expanded(child: card), const SizedBox(width: 12)])
          .toList()
        ..removeLast(),
    );
  }

  Widget _buildStatCard(String label, int value, IconData icon,
      {Color? color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminTheme.surfaceColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminTheme.borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color ?? AdminTheme.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value.toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AdminTheme.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(ProductFilter filter) {
    final isMobile = Responsive.isMobile(context);

    final searchField = TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search products...',
        prefixIcon: const Icon(LucideIcons.search, size: 18),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(LucideIcons.x, size: 16),
                onPressed: () {
                  _searchController.clear();
                  ref.read(productFilterProvider.notifier).state =
                      filter.copyWith(searchQuery: null);
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminTheme.borderColor),
        ),
        filled: true,
        fillColor: AdminTheme.surfaceColor,
      ),
      onChanged: (value) {
        ref.read(productFilterProvider.notifier).state = filter.copyWith(
          searchQuery: value.isEmpty ? null : value,
        );
      },
    );

    final filterButton = OutlinedButton.icon(
      onPressed: () => setState(() => _showFilters = !_showFilters),
      icon: Icon(
        _showFilters ? LucideIcons.chevronUp : LucideIcons.filter,
        size: 16,
      ),
      label: Text(_showFilters ? 'Hide Filters' : 'Filters'),
    );

    final sortDropdown = _buildSortDropdown(filter);

    if (isMobile) {
      return Column(
        children: [
          searchField,
          const SizedBox(height: 12),
          Row(
            children: [
              filterButton,
              const SizedBox(width: 12),
              Expanded(child: sortDropdown),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: searchField),
        const SizedBox(width: 12),
        filterButton,
        const SizedBox(width: 12),
        sortDropdown,
      ],
    );
  }

  Widget _buildSortDropdown(ProductFilter filter) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AdminTheme.borderColor),
        borderRadius: BorderRadius.circular(8),
        color: AdminTheme.surfaceColor,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ProductSortOption>(
          value: filter.sortBy,
          items: const [
            DropdownMenuItem(
              value: ProductSortOption.updatedAt,
              child: Text('Last Updated'),
            ),
            DropdownMenuItem(
              value: ProductSortOption.createdAt,
              child: Text('Date Created'),
            ),
            DropdownMenuItem(
              value: ProductSortOption.name,
              child: Text('Name'),
            ),
            DropdownMenuItem(
              value: ProductSortOption.basePrice,
              child: Text('Price'),
            ),
            DropdownMenuItem(
              value: ProductSortOption.stock,
              child: Text('Stock'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              ref.read(productFilterProvider.notifier).state = filter.copyWith(
                sortBy: value,
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildAdvancedFilters(ProductFilter filter) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminTheme.surfaceColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminTheme.borderColor),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          // Category filter
          SizedBox(
            width: 200,
            child: categoriesAsync.when(
              data: (categories) => DropdownButtonFormField<String>(
                initialValue: filter.categoryId,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('All')),
                  ...categories.map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name),
                      )),
                ],
                onChanged: (value) {
                  ref.read(productFilterProvider.notifier).state = filter.copyWith(
                    categoryId: value,
                  );
                },
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          // Status filter
          SizedBox(
            width: 150,
            child: DropdownButtonFormField<bool?>(
              initialValue: filter.isActive,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: null, child: Text('All')),
                DropdownMenuItem(value: true, child: Text('Active')),
                DropdownMenuItem(value: false, child: Text('Inactive')),
              ],
              onChanged: (value) {
                ref.read(productFilterProvider.notifier).state = filter.copyWith(
                  isActive: value,
                );
              },
            ),
          ),

          // Stock status
          FilterChip(
            label: const Text('Low Stock'),
            selected: filter.isLowStock == true,
            onSelected: (selected) {
              ref.read(productFilterProvider.notifier).state = filter.copyWith(
                isLowStock: selected ? true : null,
              );
            },
          ),
          FilterChip(
            label: const Text('Out of Stock'),
            selected: filter.isOutOfStock == true,
            onSelected: (selected) {
              ref.read(productFilterProvider.notifier).state = filter.copyWith(
                isOutOfStock: selected ? true : null,
              );
            },
          ),
          FilterChip(
            label: const Text('Featured'),
            selected: filter.isFeatured == true,
            onSelected: (selected) {
              ref.read(productFilterProvider.notifier).state = filter.copyWith(
                isFeatured: selected ? true : null,
              );
            },
          ),

          // Clear filters
          TextButton.icon(
            onPressed: () {
              _searchController.clear();
              ref.read(productFilterProvider.notifier).state =
                  const ProductFilter();
            },
            icon: const Icon(LucideIcons.x, size: 16),
            label: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsTable(List<AdminProduct> products) {
    final selectedProducts = ref.watch(selectedProductsProvider);

    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              LucideIcons.packageOpen,
              size: 64,
              color: AdminTheme.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              'No products found',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AdminTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => context.go('/products/create'),
              icon: const Icon(LucideIcons.plus, size: 16),
              label: const Text('Add Your First Product'),
            ),
          ],
        ),
      );
    }

    return DataTable2(
      columnSpacing: 16,
      horizontalMargin: 16,
      minWidth: 900,
      headingRowColor: WidgetStateProperty.all(
        AdminTheme.backgroundColor,
      ),
      dataRowHeight: 72,
      columns: [
        DataColumn2(
          label: Checkbox(
            value: selectedProducts.length == products.length &&
                products.isNotEmpty,
            tristate: true,
            onChanged: (value) {
              if (value == true) {
                ref.read(selectedProductsProvider.notifier).state =
                    products.map((p) => p.id).toSet();
              } else {
                ref.read(selectedProductsProvider.notifier).state = {};
              }
            },
          ),
          size: ColumnSize.S,
          fixedWidth: 50,
        ),
        const DataColumn2(
          label: Text('Product'),
          size: ColumnSize.L,
        ),
        const DataColumn2(
          label: Text('SKU'),
          size: ColumnSize.S,
        ),
        const DataColumn2(
          label: Text('Price'),
          size: ColumnSize.S,
        ),
        const DataColumn2(
          label: Text('Stock'),
          size: ColumnSize.S,
        ),
        const DataColumn2(
          label: Text('Status'),
          size: ColumnSize.S,
        ),
        const DataColumn2(
          label: Text('Actions'),
          size: ColumnSize.S,
          fixedWidth: 120,
        ),
      ],
      rows: products.map((product) => _buildProductRow(product)).toList(),
    );
  }

  DataRow2 _buildProductRow(AdminProduct product) {
    final selectedProducts = ref.watch(selectedProductsProvider);
    final isSelected = selectedProducts.contains(product.id);

    return DataRow2(
      selected: isSelected,
      onSelectChanged: (_) => _toggleSelection(product.id),
      cells: [
        DataCell(
          Checkbox(
            value: isSelected,
            onChanged: (_) => _toggleSelection(product.id),
          ),
        ),
        DataCell(
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: product.images.isNotEmpty
                    ? Image.network(
                        product.images.first,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPlaceholder(),
                      )
                    : _buildPlaceholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (product.categoryName != null)
                      Text(
                        product.categoryName!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AdminTheme.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          onTap: () => context.go('/products/${product.id}/edit'),
        ),
        DataCell(Text(product.sku ?? '-')),
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '₹${product.effectivePrice.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (product.isOnSale)
                Text(
                  '₹${product.basePrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AdminTheme.textSecondary,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),
        ),
        DataCell(_buildStockBadge(product)),
        DataCell(
          Row(
            children: [
              _buildStatusBadge(product.isActive),
              if (product.isFeatured) ...[
                const SizedBox(width: 8),
                const Icon(
                  LucideIcons.star,
                  size: 14,
                  color: AdminTheme.warningColor,
                ),
              ],
            ],
          ),
        ),
        DataCell(
          Row(
            children: [
              IconButton(
                icon: const Icon(LucideIcons.edit, size: 16),
                tooltip: 'Edit',
                onPressed: () => context.go('/products/${product.id}/edit'),
              ),
              IconButton(
                icon: const Icon(LucideIcons.trash2, size: 16),
                tooltip: 'Delete',
                color: AdminTheme.errorColor,
                onPressed: () => _showDeleteDialog(product),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AdminTheme.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        LucideIcons.image,
        size: 20,
        color: AdminTheme.textMuted,
      ),
    );
  }

  Widget _buildStockBadge(AdminProduct product) {
    Color bgColor;
    Color textColor;
    String text;

    if (product.isOutOfStock) {
      bgColor = AdminTheme.errorColor.withAlpha(20);
      textColor = AdminTheme.errorColor;
      text = 'Out of Stock';
    } else if (product.isLowStock) {
      bgColor = AdminTheme.warningColor.withAlpha(20);
      textColor = AdminTheme.warningColor;
      text = '${product.stock} left';
    } else {
      bgColor = AdminTheme.successColor.withAlpha(20);
      textColor = AdminTheme.successColor;
      text = '${product.stock} in stock';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? AdminTheme.successColor.withAlpha(20)
            : AdminTheme.textMuted.withAlpha(20),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: isActive ? AdminTheme.successColor : AdminTheme.textMuted,
        ),
      ),
    );
  }

  void _toggleSelection(String productId) {
    final selected = ref.read(selectedProductsProvider);
    if (selected.contains(productId)) {
      ref.read(selectedProductsProvider.notifier).state =
          {...selected}..remove(productId);
    } else {
      ref.read(selectedProductsProvider.notifier).state = {
        ...selected,
        productId
      };
    }
  }

  void _showDeleteDialog(AdminProduct product) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text(
            'Are you sure you want to delete "${product.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await ref
                    .read(productsServiceProvider)
                    .deleteProduct(product.id);
                scaffoldMessenger.showSnackBar(
                  const SnackBar(content: Text('Product deleted')),
                );
              } catch (e) {
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text('Delete failed: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: AdminTheme.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showBulkDeleteDialog(Set<String> productIds) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Products'),
        content: Text(
            'Are you sure you want to delete ${productIds.length} products? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await ref
                    .read(productsServiceProvider)
                    .bulkDelete(productIds.toList());
                ref.read(selectedProductsProvider.notifier).state = {};
                scaffoldMessenger.showSnackBar(
                  const SnackBar(content: Text('Products deleted')),
                );
              } catch (e) {
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text('Bulk delete failed: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: AdminTheme.errorColor,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  // ───────────────── CSV EXPORT ─────────────────

  void _exportProducts() async {
    try {
      final productsAsync = ref.read(productsProvider);
      final products = productsAsync.valueOrNull ?? [];
      if (products.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No products to export')),
        );
        return;
      }

      final rows = <List<dynamic>>[
        [
          'name', 'description', 'category', 'base_price', 'sale_price',
          'delivery_charge', 'stock', 'weight_kg', 'image_url', 'sku',
          'active', 'featured', 'cod', 'return_eligible', 'return_days',
        ],
        ...products.map((p) => [
              p.name,
              p.description,
              p.categoryName ?? p.categoryId,
              p.basePrice,
              p.salePrice ?? '',
              p.deliveryCharge,
              p.stock,
              p.weight ?? '',
              p.images.isNotEmpty ? p.images.join('|') : '',
              p.sku ?? '',
              p.isActive ? 'Yes' : 'No',
              p.isFeatured ? 'Yes' : 'No',
              p.codAvailable ? 'Yes' : 'No',
              p.returnEligible ? 'Yes' : 'No',
              p.returnDays,
            ]),
      ];

      final csv = const ListToCsvConverter().convert(rows);
      await Clipboard.setData(ClipboardData(text: csv));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  '✅ Products CSV copied to clipboard! Paste in a text file and save as .csv')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  // ───────────────── CSV IMPORT ─────────────────

  /// Strip BOM and zero-width invisible chars that break CSV parsing.
  static String _stripInvisible(String s) {
    return s
        .replaceAll('\uFEFF', '')
        .replaceAll('\u200B', '')
        .replaceAll('\u200C', '')
        .replaceAll('\u200D', '')
        .trim();
  }

  void _importProducts() async {
    try {
      // Step 1 — show format dialog
      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(LucideIcons.fileSpreadsheet, color: Colors.green),
              SizedBox(width: 10),
              Text('Import Products from CSV'),
            ],
          ),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CSV header row example (case-insensitive):',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: const SelectableText(
                      'name,description,category,base_price,sale_price,delivery_charge,stock,weight_kg,image_url,sku,active,featured,cod,return_eligible,return_days',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Required columns:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('• name — Product name'),
                        Text('• description — Product description'),
                        Text('• category — Category name (must exist)'),
                        Text('• base_price — Original / MRP price (> 0)'),
                        Text('• stock — Quantity (≥ 0)'),
                        SizedBox(height: 8),
                        Text('Optional columns:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('• sale_price — Must be ≤ base_price'),
                        Text('• delivery_charge — default ₹50'),
                        Text('• weight_kg — weight in kg'),
                        Text('• image_url — Image URLs (use | for multiple: url1|url2|url3)'),
                        Text('• sku — SKU code'),
                        Text('• active — Yes/No (default: Yes)'),
                        Text('• featured — Yes/No (default: No)'),
                        Text('• cod — Yes/No (default: Yes)'),
                        Text('• return_eligible — Yes/No (default: Yes)'),
                        Text('• return_days — 1-7 (default: 7)'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(LucideIcons.info, size: 16, color: Colors.blue),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Existing products will NOT be affected. CSV only creates new products. Rows with errors are skipped — successful rows still import.',
                            style: TextStyle(fontSize: 13, color: Colors.blue),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(LucideIcons.upload, size: 16),
              label: const Text('Choose CSV File'),
            ),
          ],
        ),
      );

      if (proceed != true) return;

      // Step 2 — pick file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );

      if (result == null || result.files.single.bytes == null) return;

      // Step 3 — decode & strip BOM / invisible chars
      String csvString = String.fromCharCodes(result.files.single.bytes!);
      csvString = _stripInvisible(csvString);

      // Step 4 — auto-detect delimiter (comma vs tab) & parse rows
      // If the first line has more tabs than commas, treat as TSV
      final firstLine = csvString.split('\n').first;
      final tabCount = '\t'.allMatches(firstLine).length;
      final commaCount = ','.allMatches(firstLine).length;
      final delimiter = (tabCount > commaCount) ? '\t' : ',';

      final rows = CsvToListConverter(
        fieldDelimiter: delimiter,
        eol: '\n',
        shouldParseNumbers: false,
      ).convert(csvString);

      // Remove fully blank rows
      final nonBlankRows = rows
          .where((r) => r.any((c) => c.toString().trim().isNotEmpty))
          .toList();

      if (nonBlankRows.isEmpty) {
        _showError('CSV file is empty');
        return;
      }
      if (nonBlankRows.length < 2) {
        _showError('CSV must have a header row and at least one data row');
        return;
      }

      // Step 5 — parse & validate headers
      final headers = nonBlankRows.first
          .map((e) => _stripInvisible(e.toString().toLowerCase()))
          .toList();

      final nameIdx = headers.indexOf('name');
      final descIdx = headers.indexOf('description');
      final categoryIdx = headers.indexOf('category');
      final basePriceIdx = headers.indexOf('base_price');
      final stockIdx = headers.indexOf('stock');

      // Check required headers
      final missingHeaders = <String>[];
      if (nameIdx == -1) missingHeaders.add('name');
      if (descIdx == -1) missingHeaders.add('description');
      if (categoryIdx == -1) missingHeaders.add('category');
      if (basePriceIdx == -1) missingHeaders.add('base_price');
      if (stockIdx == -1) missingHeaders.add('stock');

      if (missingHeaders.isNotEmpty) {
        _showError(
            'CSV is missing required headers: ${missingHeaders.join(', ')}');
        return;
      }

      // Optional column indices
      final salePriceIdx = headers.indexOf('sale_price');
      final deliveryIdx = headers.indexOf('delivery_charge');
      final weightIdx = headers.indexOf('weight_kg');
      final imageUrlIdx = headers.indexOf('image_url');
      final skuIdx = headers.indexOf('sku');
      final activeIdx = headers.indexOf('active');
      final featuredIdx = headers.indexOf('featured');
      final codIdx = headers.indexOf('cod');
      final returnIdx = headers.indexOf('return_eligible');
      final returnDaysIdx = headers.indexOf('return_days');

      // Step 6 — category name→id mapping
      final categoriesAsync = ref.read(categoriesProvider);
      final categories = categoriesAsync.valueOrNull ?? [];
      final categoryMap = {
        for (var c in categories) c.name.toLowerCase().trim(): c.id,
      };

      // Step 7 — VALIDATION PASS: validate all rows first, collect valid products
      int failed = 0;
      final rowErrors = <String>[];
      final validProducts = <AdminProduct>[];

      for (int i = 1; i < nonBlankRows.length; i++) {
        final rowNum = i + 1;
        try {
          final row = nonBlankRows[i];

          String cell(int idx) {
            if (idx < 0 || idx >= row.length) return '';
            return _stripInvisible(row[idx].toString());
          }

          final name = cell(nameIdx);
          if (name.isEmpty) {
            rowErrors.add('Row $rowNum: "name" is empty');
            failed++;
            continue;
          }

          final description = cell(descIdx);
          if (description.isEmpty) {
            rowErrors.add('Row $rowNum: "description" is empty');
            failed++;
            continue;
          }

          final rawCategory = cell(categoryIdx);
          if (rawCategory.isEmpty) {
            rowErrors.add('Row $rowNum: "category" is empty');
            failed++;
            continue;
          }
          final categoryId = categoryMap[rawCategory.toLowerCase()];
          if (categoryId == null || categoryId.isEmpty) {
            rowErrors.add(
                'Row $rowNum: category "$rawCategory" not found — create it first');
            failed++;
            continue;
          }

          final basePrice = double.tryParse(cell(basePriceIdx));
          if (basePrice == null || basePrice <= 0) {
            rowErrors.add(
                'Row $rowNum: "base_price" must be a positive number, got "${cell(basePriceIdx)}"');
            failed++;
            continue;
          }

          final stock = int.tryParse(cell(stockIdx));
          if (stock == null || stock < 0) {
            rowErrors.add(
                'Row $rowNum: "stock" must be a non-negative integer, got "${cell(stockIdx)}"');
            failed++;
            continue;
          }

          double? salePrice;
          if (salePriceIdx >= 0 && cell(salePriceIdx).isNotEmpty) {
            salePrice = double.tryParse(cell(salePriceIdx));
            if (salePrice != null && salePrice > basePrice) {
              rowErrors.add(
                  'Row $rowNum: sale_price ($salePrice) > base_price ($basePrice)');
              failed++;
              continue;
            }
          }

          List<String> images = [];
          if (imageUrlIdx >= 0 && cell(imageUrlIdx).isNotEmpty) {
            // Support multiple images separated by pipe |
            final rawUrls = cell(imageUrlIdx).split('|');
            for (var rawUrl in rawUrls) {
              var url = rawUrl.trim();
              if (url.isEmpty) continue;
              // Auto-fix old bucket name (.appspot.com → .firebasestorage.app)
              url = url.replaceAll(
                'shopistr-519cd.appspot.com',
                'shopistr-519cd.firebasestorage.app',
              );
              if (Uri.tryParse(url)?.hasScheme ?? false) {
                images.add(url);
              }
            }
          }

          final deliveryCharge = deliveryIdx >= 0
              ? (double.tryParse(cell(deliveryIdx)) ?? 50.0)
              : 50.0;
          final weight =
              weightIdx >= 0 ? double.tryParse(cell(weightIdx)) : null;
          final sku = skuIdx >= 0 ? cell(skuIdx) : null;
          final isActive = activeIdx >= 0
              ? cell(activeIdx).toLowerCase() != 'no'
              : true;
          final isFeatured = featuredIdx >= 0
              ? cell(featuredIdx).toLowerCase() == 'yes'
              : false;
          final codAvailable = codIdx >= 0
              ? cell(codIdx).toLowerCase() != 'no'
              : true;
          final returnEligible = returnIdx >= 0
              ? cell(returnIdx).toLowerCase() != 'no'
              : true;
          final returnDays = returnDaysIdx >= 0
              ? (int.tryParse(cell(returnDaysIdx)) ?? 7)
              : 7;

          validProducts.add(AdminProduct(
            id: '',
            name: name,
            description: description,
            categoryId: categoryId,
            categoryName: rawCategory,
            basePrice: basePrice,
            salePrice: salePrice,
            deliveryCharge: deliveryCharge,
            stock: stock,
            images: images,
            isActive: isActive,
            isFeatured: isFeatured,
            codAvailable: codAvailable,
            returnEligible: returnEligible,
            returnDays: returnDays,
            sku: (sku != null && sku.isNotEmpty) ? sku : null,
            weight: weight,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ));
        } catch (e) {
          rowErrors.add('Row $rowNum: $e');
          failed++;
        }
      }

      // Step 8 — BATCH WRITE: write all valid products at once
      //   This prevents DataTable2 from rebuilding mid-loop (single stream update).
      int imported = 0;
      if (validProducts.isNotEmpty) {
        if (!mounted) return;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 20),
                Text('Importing products...'),
              ],
            ),
          ),
        );

        try {
          final db = FirebaseFirestore.instance;
          const batchLimit = 450; // Firestore limit is 500, keep margin

          for (int start = 0;
              start < validProducts.length;
              start += batchLimit) {
            final end = (start + batchLimit > validProducts.length)
                ? validProducts.length
                : start + batchLimit;
            final chunk = validProducts.sublist(start, end);
            final batch = db.batch();

            for (final product in chunk) {
              final docRef = db.collection('products').doc();
              final p = product.copyWith(
                id: docRef.id,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );
              batch.set(docRef, p.toFirestore());
            }

            await batch.commit();
            imported += chunk.length;
          }
        } catch (e) {
          rowErrors.add('Batch write error: $e');
        }

        // Close progress dialog
        if (mounted) {
          try { Navigator.pop(context); } catch (_) {}
        }

        // Small delay to let stream settle before showing summary
        await Future.delayed(const Duration(milliseconds: 300));
      }

      // Step 10 — show summary dialog
      if (mounted) {
        final totalRows = nonBlankRows.length - 1;
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  failed == totalRows
                      ? LucideIcons.alertCircle
                      : LucideIcons.checkCircle,
                  color: failed == totalRows ? Colors.red : Colors.green,
                ),
                const SizedBox(width: 10),
                const Expanded(child: Text('Import Complete')),
              ],
            ),
            content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total rows: $totalRows'),
                          if (imported > 0)
                            Text('✅ New products created: $imported',
                                style: const TextStyle(color: Colors.green)),
                          if (failed > 0)
                            Text('❌ Failed rows: $failed',
                                style: const TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                    if (rowErrors.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text('Row errors:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 200),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(10),
                          itemCount: rowErrors.length,
                          itemBuilder: (_, idx) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              rowErrors[idx],
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.red),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        try { Navigator.pop(context); } catch (_) {} // Close progress if open
      }
      _showError('Import failed: $e');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
