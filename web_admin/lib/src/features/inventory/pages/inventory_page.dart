/// Inventory Management Page
library;

import 'package:data_table_2/data_table_2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:csv/csv.dart';

import '../../../core/theme/admin_theme.dart';
import '../../../core/widgets/responsive.dart';
import '../models/inventory_item.dart';
import '../providers/inventory_provider.dart';

/// Inventory management page
class InventoryPage extends ConsumerStatefulWidget {
  const InventoryPage({super.key});

  @override
  ConsumerState<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends ConsumerState<InventoryPage> {
  final _searchController = TextEditingController();
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inventoryAsync = ref.watch(inventoryProvider);
    final filter = ref.watch(inventoryFilterProvider);
    final statsAsync = ref.watch(inventoryStatsProvider);

    return Scaffold(
      backgroundColor: AdminTheme.backgroundColor,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(context),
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

          // Inventory table
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AdminTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AdminTheme.borderColor),
              ),
              child: inventoryAsync.when(
                data: (items) => _buildInventoryTable(items),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text('Error loading inventory: $error'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final titleColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Inventory',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Manage stock levels and track inventory',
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
        const PopupMenuItem(
          value: 'export',
          child: Row(
            children: [
              Icon(LucideIcons.download, size: 18),
              SizedBox(width: 12),
              Text('Export'),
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
          value: 'bulk',
          child: Row(
            children: [
              Icon(LucideIcons.settings2, size: 18),
              SizedBox(width: 12),
              Text('Bulk Adjust'),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'export':
            _exportInventory();
          case 'import':
            _importInventory();
          case 'bulk':
            _showBulkAdjustDialog();
        }
      },
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: titleColumn),
        moreMenu,
      ],
    );
  }

  Widget _buildStatsCards(InventoryStats stats) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);

    final cards = [
      _buildStatCard('Total Products', stats.totalProducts.toString(),
          LucideIcons.package),
      _buildStatCard('Total Stock', stats.totalStock.toString(),
          LucideIcons.boxes,
          color: AdminTheme.primaryColor),
      _buildStatCard(
          'Low Stock', stats.lowStockCount.toString(), LucideIcons.alertTriangle,
          color: AdminTheme.warningColor),
      _buildStatCard('Out of Stock', stats.outOfStockCount.toString(),
          LucideIcons.xCircle,
          color: AdminTheme.errorColor),
      _buildStatCard('Inventory Value', currencyFormat.format(stats.totalValue),
          LucideIcons.dollarSign,
          color: AdminTheme.successColor),
    ];

    if (isMobile || isTablet) {
      final columns = isMobile ? 2 : 3;
      return LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = (constraints.maxWidth - (columns - 1) * 12) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: cards.map((card) => SizedBox(width: cardWidth, child: card)).toList(),
          );
        },
      );
    }

    return Row(
      children: [
        Expanded(child: cards[0]),
        const SizedBox(width: 12),
        Expanded(child: cards[1]),
        const SizedBox(width: 12),
        Expanded(child: cards[2]),
        const SizedBox(width: 12),
        Expanded(child: cards[3]),
        const SizedBox(width: 12),
        Expanded(child: cards[4]),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon,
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
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(InventoryFilter filter) {
    final isMobile = Responsive.isMobile(context);

    final searchField = Expanded(
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by product name or SKU...',
          prefixIcon: const Icon(LucideIcons.search, size: 18),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(LucideIcons.x, size: 16),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(inventoryFilterProvider.notifier).state =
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
          ref.read(inventoryFilterProvider.notifier).state = filter.copyWith(
            searchQuery: value.isEmpty ? null : value,
          );
        },
      ),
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
          Row(children: [searchField]),
          const SizedBox(height: 8),
          Row(
            children: [
              filterButton,
              const SizedBox(width: 12),
              sortDropdown,
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        searchField,
        const SizedBox(width: 12),
        filterButton,
        const SizedBox(width: 12),
        sortDropdown,
      ],
    );
  }

  Widget _buildSortDropdown(InventoryFilter filter) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AdminTheme.borderColor),
        borderRadius: BorderRadius.circular(8),
        color: AdminTheme.surfaceColor,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<InventorySortOption>(
          value: filter.sortBy,
          items: const [
            DropdownMenuItem(
              value: InventorySortOption.stock,
              child: Text('Stock Level'),
            ),
            DropdownMenuItem(
              value: InventorySortOption.name,
              child: Text('Name'),
            ),
            DropdownMenuItem(
              value: InventorySortOption.lastUpdated,
              child: Text('Last Updated'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              ref.read(inventoryFilterProvider.notifier).state = filter.copyWith(
                sortBy: value,
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildAdvancedFilters(InventoryFilter filter) {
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
          FilterChip(
            label: const Text('Low Stock'),
            selected: filter.isLowStock == true,
            onSelected: (selected) {
              ref.read(inventoryFilterProvider.notifier).state = filter.copyWith(
                isLowStock: selected ? true : null,
              );
            },
          ),
          FilterChip(
            label: const Text('Out of Stock'),
            selected: filter.isOutOfStock == true,
            onSelected: (selected) {
              ref.read(inventoryFilterProvider.notifier).state = filter.copyWith(
                isOutOfStock: selected ? true : null,
              );
            },
          ),
          TextButton.icon(
            onPressed: () {
              _searchController.clear();
              ref.read(inventoryFilterProvider.notifier).state =
                  const InventoryFilter();
            },
            icon: const Icon(LucideIcons.x, size: 16),
            label: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryTable(List<InventoryItem> items) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              LucideIcons.boxes,
              size: 64,
              color: AdminTheme.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              'No inventory items found',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AdminTheme.textSecondary,
                  ),
            ),
          ],
        ),
      );
    }

    return DataTable2(
      columnSpacing: 16,
      horizontalMargin: 16,
      minWidth: 800,
      headingRowColor: WidgetStateProperty.all(
        AdminTheme.backgroundColor,
      ),
      dataRowHeight: 72,
      columns: const [
        DataColumn2(
          label: Text('Product'),
          size: ColumnSize.L,
        ),
        DataColumn2(
          label: Text('SKU'),
          size: ColumnSize.S,
        ),
        DataColumn2(
          label: Text('Stock'),
          size: ColumnSize.S,
        ),
        DataColumn2(
          label: Text('Available'),
          size: ColumnSize.S,
        ),
        DataColumn2(
          label: Text('Status'),
          size: ColumnSize.S,
        ),
        DataColumn2(
          label: Text('Last Updated'),
          size: ColumnSize.M,
        ),
        DataColumn2(
          label: Text('Actions'),
          size: ColumnSize.S,
          fixedWidth: 100,
        ),
      ],
      rows: items.map((item) {
        return DataRow2(
          cells: [
            DataCell(
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: item.productImage != null
                        ? Image.network(
                            item.productImage!,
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
                          item.productName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.categoryName != null)
                          Text(
                            item.categoryName!,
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
            ),
            DataCell(Text(item.sku ?? '-')),
            DataCell(
              Text(
                item.stock.toString(),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            DataCell(
              Text(
                item.availableStock.toString(),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: item.isOutOfStock
                      ? AdminTheme.errorColor
                      : item.isLowStock
                          ? AdminTheme.warningColor
                          : null,
                ),
              ),
            ),
            DataCell(_buildStockBadge(item)),
            DataCell(Text(dateFormat.format(item.lastUpdated))),
            DataCell(
              Row(
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.edit, size: 16),
                    tooltip: 'Adjust Stock',
                    onPressed: () => _showAdjustStockDialog(item),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.history, size: 16),
                    tooltip: 'View History',
                    onPressed: () => _showHistoryDialog(item),
                  ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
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

  Widget _buildStockBadge(InventoryItem item) {
    Color bgColor;
    Color textColor;
    String text;

    if (item.isOutOfStock) {
      bgColor = AdminTheme.errorColor.withAlpha(20);
      textColor = AdminTheme.errorColor;
      text = 'Out of Stock';
    } else if (item.isLowStock) {
      bgColor = AdminTheme.warningColor.withAlpha(20);
      textColor = AdminTheme.warningColor;
      text = 'Low Stock';
    } else {
      bgColor = AdminTheme.successColor.withAlpha(20);
      textColor = AdminTheme.successColor;
      text = 'In Stock';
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

  void _showAdjustStockDialog(InventoryItem item) {
    final stockController = TextEditingController(text: item.stock.toString());
    final reasonController = TextEditingController();
    InventoryAction selectedAction = InventoryAction.adjustment;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Adjust Stock: ${item.productName}'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Stock: ${item.stock}',
                  style: const TextStyle(color: AdminTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: stockController,
                  decoration: const InputDecoration(
                    labelText: 'New Stock Quantity',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<InventoryAction>(
                  initialValue: selectedAction,
                  decoration: const InputDecoration(
                    labelText: 'Reason',
                    border: OutlineInputBorder(),
                  ),
                  items: InventoryAction.values
                      .where((a) => a != InventoryAction.orderPlaced)
                      .map((action) => DropdownMenuItem(
                            value: action,
                            child: Text(action.label),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedAction = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: reasonController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final newStock = int.tryParse(stockController.text);
                if (newStock == null) return;

                Navigator.pop(context);

                try {
                  await ref.read(inventoryServiceProvider).adjustStock(
                        productId: item.productId,
                        newStock: newStock,
                        action: selectedAction,
                        reason: reasonController.text.isEmpty
                            ? null
                            : reasonController.text,
                      );

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Stock updated')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: AdminTheme.errorColor,
                      ),
                    );
                  }
                }
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showHistoryDialog(InventoryItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Stock History: ${item.productName}'),
        content: SizedBox(
          width: 600,
          height: 400,
          child: Consumer(
            builder: (context, ref, _) {
              final logsAsync =
                  ref.watch(inventoryLogsProvider(item.productId));

              return logsAsync.when(
                data: (logs) {
                  if (logs.isEmpty) {
                    return const Center(child: Text('No history available'));
                  }

                  final dateFormat = DateFormat('MMM dd, yyyy HH:mm');

                  return ListView.separated(
                    itemCount: logs.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      return ListTile(
                        leading: Icon(
                          log.change > 0
                              ? LucideIcons.arrowUp
                              : log.change < 0
                                  ? LucideIcons.arrowDown
                                  : LucideIcons.minus,
                          color: log.change > 0
                              ? AdminTheme.successColor
                              : log.change < 0
                                  ? AdminTheme.errorColor
                                  : AdminTheme.textMuted,
                        ),
                        title: Row(
                          children: [
                            Text(log.action.label),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: log.change > 0
                                    ? AdminTheme.successColor.withAlpha(20)
                                    : log.change < 0
                                        ? AdminTheme.errorColor.withAlpha(20)
                                        : AdminTheme.backgroundColor,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${log.change > 0 ? '+' : ''}${log.change}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: log.change > 0
                                      ? AdminTheme.successColor
                                      : log.change < 0
                                          ? AdminTheme.errorColor
                                          : AdminTheme.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${log.previousStock} → ${log.newStock} units'),
                            if (log.reason != null)
                              Text(
                                log.reason!,
                                style: const TextStyle(
                                  color: AdminTheme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                        trailing: Text(
                          dateFormat.format(log.timestamp),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AdminTheme.textSecondary,
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('Error: $error')),
              );
            },
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showBulkAdjustDialog() {
    // TODO: Implement bulk adjust dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bulk adjust coming soon')),
    );
  }

  void _importInventory() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );

      if (result != null && result.files.single.bytes != null) {
        final csvString = String.fromCharCodes(result.files.single.bytes!);
        final rows = const CsvToListConverter().convert(csvString);

        if (rows.isEmpty) {
          _showError('CSV file is empty');
          return;
        }

        // Parse header row
        final headers =
            rows.first.map((e) => e.toString().toLowerCase()).toList();
        final skuIndex = headers.indexOf('sku');
        final stockIndex = headers.indexOf('stock');

        if (skuIndex == -1 || stockIndex == -1) {
          _showError('CSV must have "sku" and "stock" columns');
          return;
        }

        // Parse data rows
        final dataRows = rows.skip(1).map((row) {
          return {
            'sku': row[skuIndex],
            'stock': row[stockIndex],
          };
        }).toList();

        // Import
        final importResult =
            await ref.read(inventoryServiceProvider).importFromCSV(dataRows);

        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Import Complete'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Successfully updated: ${importResult.success}'),
                  Text('Failed: ${importResult.failed}'),
                  if (importResult.errors.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Errors:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ...importResult.errors.take(5).map((e) => Text(e)),
                    if (importResult.errors.length > 5)
                      Text('...and ${importResult.errors.length - 5} more'),
                  ],
                ],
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
      }
    } catch (e) {
      _showError('Failed to import: $e');
    }
  }

  void _exportInventory() async {
    final items = ref.read(inventoryProvider).value ?? [];

    if (items.isEmpty) {
      _showError('No inventory data to export');
      return;
    }

    // Create CSV
    final rows = [
      ['SKU', 'Product Name', 'Stock', 'Available', 'Status', 'Last Updated'],
      ...items.map((item) => [
            item.sku ?? '',
            item.productName,
            item.stock,
            item.availableStock,
            item.isOutOfStock
                ? 'Out of Stock'
                : item.isLowStock
                    ? 'Low Stock'
                    : 'In Stock',
            item.lastUpdated.toIso8601String(),
          ]),
    ];

    final csv = const ListToCsvConverter().convert(rows);

    // Download
    // For web, we'd use html.AnchorElement
    // For now, just show a success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exported ${items.length} items'),
        action: SnackBarAction(
          label: 'Copy',
          onPressed: () {
            Clipboard.setData(ClipboardData(text: csv));
          },
        ),
      ),
    );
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
