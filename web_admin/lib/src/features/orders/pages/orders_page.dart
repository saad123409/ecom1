/// Orders List Page
library;

import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/admin_theme.dart';
import '../../../core/widgets/responsive.dart';
import '../models/admin_order.dart';
import '../providers/orders_provider.dart';

/// Orders list page
class OrdersPage extends ConsumerStatefulWidget {
  const OrdersPage({super.key});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage> {
  final _searchController = TextEditingController();
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersProvider);
    final filter = ref.watch(orderFilterProvider);
    final selectedOrders = ref.watch(selectedOrdersProvider);
    final statsAsync = ref.watch(orderStatsProvider);

    return Scaffold(
      backgroundColor: AdminTheme.backgroundColor,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(context, selectedOrders),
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

          // Orders table
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AdminTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AdminTheme.borderColor),
              ),
              child: ordersAsync.when(
                data: (orders) => _buildOrdersTable(orders),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text('Error loading orders: $error'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Set<String> selectedOrders) {
    final titleColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Orders',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Manage customer orders',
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
              Text('Export CSV'),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'export':
            _exportOrders();
        }
      },
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: titleColumn),
        if (selectedOrders.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              '${selectedOrders.length} selected',
              style: const TextStyle(color: AdminTheme.textSecondary, fontSize: 13),
            ),
          ),
        moreMenu,
      ],
    );
  }

  Widget _buildStatsCards(OrderStats stats) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);

    final cards = [
      _buildStatCard('Total Orders', stats.totalOrders.toString(),
          LucideIcons.shoppingCart),
      _buildStatCard('Pending', stats.pendingOrders.toString(),
          LucideIcons.clock,
          color: AdminTheme.warningColor),
      _buildStatCard('Processing', stats.processingOrders.toString(),
          LucideIcons.packageSearch,
          color: AdminTheme.primaryColor),
      _buildStatCard('Completed', stats.completedOrders.toString(),
          LucideIcons.checkCircle,
          color: AdminTheme.successColor),
      _buildStatCard("Today's Revenue", currencyFormat.format(stats.todayRevenue),
          LucideIcons.dollarSign,
          color: AdminTheme.successColor),
    ];

    if (isMobile || isTablet) {
      final columns = isMobile ? 2 : 3;
      return LayoutBuilder(
        builder: (context, constraints) {
          final spacing = 12.0;
          final cardWidth = (constraints.maxWidth - spacing * (columns - 1)) / columns;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: cards.map((card) => SizedBox(width: cardWidth, child: card)).toList(),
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

  Widget _buildSearchAndFilters(OrderFilter filter) {
    final isMobile = Responsive.isMobile(context);

    final searchField = TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search by order ID, email, or tracking...',
        prefixIcon: const Icon(LucideIcons.search, size: 18),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(LucideIcons.x, size: 16),
                onPressed: () {
                  _searchController.clear();
                  ref.read(orderFilterProvider.notifier).state =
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
        ref.read(orderFilterProvider.notifier).state = filter.copyWith(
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

    if (isMobile) {
      return Column(
        children: [
          searchField,
          const SizedBox(height: 8),
          Row(
            children: [
              filterButton,
              const SizedBox(width: 12),
              Expanded(child: _buildStatusFilter(filter)),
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
        _buildStatusFilter(filter),
      ],
    );
  }

  Widget _buildStatusFilter(OrderFilter filter) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AdminTheme.borderColor),
        borderRadius: BorderRadius.circular(8),
        color: AdminTheme.surfaceColor,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<OrderStatus?>(
          value: filter.status,
          hint: const Text('All Status'),
          items: [
            const DropdownMenuItem(value: null, child: Text('All Status')),
            ...OrderStatus.values.map((status) => DropdownMenuItem(
                  value: status,
                  child: Text(status.label),
                )),
          ],
          onChanged: (value) {
            ref.read(orderFilterProvider.notifier).state = filter.copyWith(
              status: value,
            );
          },
        ),
      ),
    );
  }

  Widget _buildAdvancedFilters(OrderFilter filter) {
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
          // Payment status filter
          SizedBox(
            width: 180,
            child: DropdownButtonFormField<PaymentStatus?>(
              initialValue: filter.paymentStatus,
              decoration: const InputDecoration(
                labelText: 'Payment Status',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('All')),
                ...PaymentStatus.values.map((status) => DropdownMenuItem(
                      value: status,
                      child: Text(status.label),
                    )),
              ],
              onChanged: (value) {
                ref.read(orderFilterProvider.notifier).state = filter.copyWith(
                  paymentStatus: value,
                );
              },
            ),
          ),

          // Date range
          SizedBox(
            width: 180,
            child: TextFormField(
              decoration: const InputDecoration(
                labelText: 'Start Date',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                suffixIcon: Icon(LucideIcons.calendar, size: 16),
              ),
              readOnly: true,
              controller: TextEditingController(
                text: filter.startDate != null
                    ? DateFormat('MMM dd, yyyy').format(filter.startDate!)
                    : '',
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: filter.startDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  ref.read(orderFilterProvider.notifier).state =
                      filter.copyWith(startDate: date);
                }
              },
            ),
          ),

          SizedBox(
            width: 180,
            child: TextFormField(
              decoration: const InputDecoration(
                labelText: 'End Date',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                suffixIcon: Icon(LucideIcons.calendar, size: 16),
              ),
              readOnly: true,
              controller: TextEditingController(
                text: filter.endDate != null
                    ? DateFormat('MMM dd, yyyy').format(filter.endDate!)
                    : '',
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: filter.endDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  ref.read(orderFilterProvider.notifier).state =
                      filter.copyWith(endDate: date);
                }
              },
            ),
          ),

          // Clear filters
          TextButton.icon(
            onPressed: () {
              _searchController.clear();
              ref.read(orderFilterProvider.notifier).state =
                  const OrderFilter();
            },
            icon: const Icon(LucideIcons.x, size: 16),
            label: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersTable(List<AdminOrder> orders) {
    final selectedOrders = ref.watch(selectedOrdersProvider);
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              LucideIcons.shoppingCart,
              size: 64,
              color: AdminTheme.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              'No orders found',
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
      minWidth: 1000,
      headingRowColor: WidgetStateProperty.all(
        AdminTheme.backgroundColor,
      ),
      dataRowHeight: 72,
      columns: [
        DataColumn2(
          label: Checkbox(
            value:
                selectedOrders.length == orders.length && orders.isNotEmpty,
            tristate: true,
            onChanged: (value) {
              if (value == true) {
                ref.read(selectedOrdersProvider.notifier).state =
                    orders.map((o) => o.id).toSet();
              } else {
                ref.read(selectedOrdersProvider.notifier).state = {};
              }
            },
          ),
          size: ColumnSize.S,
          fixedWidth: 50,
        ),
        const DataColumn2(
          label: Text('Order ID'),
          size: ColumnSize.S,
        ),
        const DataColumn2(
          label: Text('Customer'),
          size: ColumnSize.L,
        ),
        const DataColumn2(
          label: Text('Items'),
          size: ColumnSize.S,
        ),
        const DataColumn2(
          label: Text('Total'),
          size: ColumnSize.S,
        ),
        const DataColumn2(
          label: Text('Status'),
          size: ColumnSize.S,
        ),
        const DataColumn2(
          label: Text('Payment'),
          size: ColumnSize.S,
        ),
        const DataColumn2(
          label: Text('Date'),
          size: ColumnSize.M,
        ),
        const DataColumn2(
          label: Text('Actions'),
          size: ColumnSize.S,
          fixedWidth: 100,
        ),
      ],
      rows: orders.map((order) {
        final isSelected = selectedOrders.contains(order.id);

        return DataRow2(
          selected: isSelected,
          onSelectChanged: (_) => _toggleSelection(order.id),
          cells: [
            DataCell(
              Checkbox(
                value: isSelected,
                onChanged: (_) => _toggleSelection(order.id),
              ),
            ),
            DataCell(
              Text(
                '#${order.id.substring(0, 8).toUpperCase()}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () => context.go('/orders/${order.id}'),
            ),
            DataCell(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    order.customerName ?? 'Guest',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    order.customerEmail,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AdminTheme.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            DataCell(Text('${order.itemsCount} items')),
            DataCell(
              Text(
                currencyFormat.format(order.total),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            DataCell(_buildStatusBadge(order.status)),
            DataCell(_buildPaymentBadge(order.paymentStatus)),
            DataCell(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(dateFormat.format(order.createdAt)),
                  if (order.trackingNumber != null)
                    Row(
                      children: [
                        const Icon(LucideIcons.truck, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          order.trackingNumber!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AdminTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            DataCell(
              Row(
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.eye, size: 16),
                    tooltip: 'View Details',
                    onPressed: () => context.go('/orders/${order.id}'),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(LucideIcons.moreVertical, size: 16),
                    onSelected: (action) =>
                        _handleOrderAction(order, action),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'update_status',
                        child: Text('Update Status'),
                      ),
                      const PopupMenuItem(
                        value: 'add_tracking',
                        child: Text('Add Tracking'),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'cancel',
                        child: Text(
                          'Cancel Order',
                          style: TextStyle(color: AdminTheme.errorColor),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildStatusBadge(OrderStatus status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case OrderStatus.pending:
      case OrderStatus.confirmed:
        bgColor = AdminTheme.warningColor.withAlpha(20);
        textColor = AdminTheme.warningColor;
      case OrderStatus.processing:
      case OrderStatus.shipped:
      case OrderStatus.outForDelivery:
        bgColor = AdminTheme.primaryColor.withAlpha(20);
        textColor = AdminTheme.primaryColor;
      case OrderStatus.delivered:
        bgColor = AdminTheme.successColor.withAlpha(20);
        textColor = AdminTheme.successColor;
      case OrderStatus.cancelled:
      case OrderStatus.refunded:
        bgColor = AdminTheme.errorColor.withAlpha(20);
        textColor = AdminTheme.errorColor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildPaymentBadge(PaymentStatus status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case PaymentStatus.pending:
        bgColor = AdminTheme.warningColor.withAlpha(20);
        textColor = AdminTheme.warningColor;
      case PaymentStatus.paid:
        bgColor = AdminTheme.successColor.withAlpha(20);
        textColor = AdminTheme.successColor;
      case PaymentStatus.failed:
        bgColor = AdminTheme.errorColor.withAlpha(20);
        textColor = AdminTheme.errorColor;
      case PaymentStatus.refunded:
        bgColor = AdminTheme.textMuted.withAlpha(20);
        textColor = AdminTheme.textMuted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }

  void _toggleSelection(String orderId) {
    final selected = ref.read(selectedOrdersProvider);
    if (selected.contains(orderId)) {
      ref.read(selectedOrdersProvider.notifier).state =
          {...selected}..remove(orderId);
    } else {
      ref.read(selectedOrdersProvider.notifier).state = {
        ...selected,
        orderId
      };
    }
  }

  void _handleOrderAction(AdminOrder order, String action) {
    switch (action) {
      case 'update_status':
        _showUpdateStatusDialog(order);
      case 'add_tracking':
        _showAddTrackingDialog(order);
      case 'cancel':
        _showCancelDialog(order);
    }
  }

  void _showUpdateStatusDialog(AdminOrder order) {
    OrderStatus? selectedStatus = order.status;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Update Order Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: OrderStatus.values
                .where((s) => !s.isCancelled)
                .map((status) => RadioListTile<OrderStatus>(
                      title: Text(status.label),
                      value: status,
                      groupValue: selectedStatus,
                      onChanged: (value) {
                        setDialogState(() => selectedStatus = value);
                      },
                    ))
                .toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                if (selectedStatus != null) {
                  await ref
                      .read(ordersServiceProvider)
                      .updateStatus(order.id, selectedStatus!);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Order status updated')),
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

  void _showAddTrackingDialog(AdminOrder order) {
    final controller = TextEditingController(text: order.trackingNumber);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Tracking Number'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Tracking Number',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              if (controller.text.isNotEmpty) {
                await ref
                    .read(ordersServiceProvider)
                    .addTrackingNumber(order.id, controller.text);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tracking number added')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(AdminOrder order) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to cancel this order?'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Cancellation Reason (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No, Keep Order'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref
                  .read(ordersServiceProvider)
                  .cancelOrder(order.id, reason: controller.text);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Order cancelled')),
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: AdminTheme.errorColor,
            ),
            child: const Text('Yes, Cancel Order'),
          ),
        ],
      ),
    );
  }

  void _exportOrders() async {
    // TODO: Implement CSV export
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export functionality coming soon')),
    );
  }
}
