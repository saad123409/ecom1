/// Order Detail Page
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/admin_theme.dart';
import '../../../core/widgets/responsive.dart';
import '../models/admin_order.dart';
import '../providers/orders_provider.dart';

/// Order detail page
class OrderDetailPage extends ConsumerWidget {
  final String orderId;

  const OrderDetailPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderProvider(orderId));
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AdminTheme.backgroundColor,
      body: orderAsync.when(
        data: (order) {
          if (order == null) {
            return const Center(child: Text('Order not found'));
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(context, order, ref),
              const SizedBox(height: 24),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Responsive.isMobileOrTablet(context)
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildOrderItems(context, order, currencyFormat),
                          const SizedBox(height: 24),
                          _buildSummaryCard(context, order, currencyFormat),
                          const SizedBox(height: 24),
                          _buildCustomerCard(context, order),
                          const SizedBox(height: 24),
                          if (order.shippingAddress != null)
                            _buildAddressCard(
                              context,
                              'Shipping Address',
                              order.shippingAddress!,
                            ),
                          const SizedBox(height: 24),
                          _buildActionsCard(context, order, ref),
                          const SizedBox(height: 24),
                          _buildTimelineCard(context, order, dateFormat),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Main content
                          Expanded(
                            flex: 2,
                            child: Column(
                              children: [
                                _buildOrderItems(context, order, currencyFormat),
                                const SizedBox(height: 24),
                                _buildTimelineCard(context, order, dateFormat),
                              ],
                            ),
                          ),
                          const SizedBox(width: 24),

                          // Sidebar
                          Expanded(
                            child: Column(
                              children: [
                                _buildSummaryCard(context, order, currencyFormat),
                                const SizedBox(height: 24),
                                _buildCustomerCard(context, order),
                                const SizedBox(height: 24),
                                if (order.shippingAddress != null)
                                  _buildAddressCard(
                                    context,
                                    'Shipping Address',
                                    order.shippingAddress!,
                                  ),
                                const SizedBox(height: 24),
                                _buildActionsCard(context, order, ref),
                              ],
                            ),
                          ),
                        ],
                      ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AdminOrder order, WidgetRef ref) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.go('/orders'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Order #${order.id.substring(0, 8).toUpperCase()}',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(LucideIcons.copy, size: 16),
                        tooltip: 'Copy Order ID',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: order.id));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Order ID copied to clipboard')),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _buildStatusBadge(order.status),
                      const SizedBox(width: 8),
                      _buildPaymentBadge(order.paymentStatus),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        Responsive.isMobile(context)
            ? IconButton(
                onPressed: () {
                  // TODO: Print invoice
                },
                icon: const Icon(LucideIcons.printer, size: 16),
                tooltip: 'Print Invoice',
              )
            : OutlinedButton.icon(
                onPressed: () {
                  // TODO: Print invoice
                },
                icon: const Icon(LucideIcons.printer, size: 16),
                label: const Text('Print Invoice'),
              ),
      ],
    );
  }

  Widget _buildOrderItems(
      BuildContext context, AdminOrder order, NumberFormat currencyFormat) {
    return _buildCard(
      context,
      title: 'Order Items',
      icon: LucideIcons.package,
      child: Responsive.isMobile(context)
          ? Column(
              children: [
                // Mobile: compact card layout
                ...order.items.map((item) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AdminTheme.borderColor),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: item.productImage != null
                                ? Image.network(
                                    item.productImage!,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _buildPlaceholder(),
                                  )
                                : _buildPlaceholder(),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                if (item.variantName != null)
                                  Text(
                                    item.variantName!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AdminTheme.textSecondary,
                                    ),
                                  ),
                                const SizedBox(height: 4),
                                Text(
                                  '${currencyFormat.format(item.unitPrice)} × ${item.quantity}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AdminTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            currencyFormat.format(item.total),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    )),
              ],
            )
          : Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AdminTheme.borderColor),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Expanded(flex: 3, child: Text('Product')),
                      Expanded(child: Text('Price', textAlign: TextAlign.right)),
                      Expanded(child: Text('Qty', textAlign: TextAlign.center)),
                      Expanded(child: Text('Total', textAlign: TextAlign.right)),
                    ],
                  ),
                ),

                // Items
                ...order.items.map((item) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AdminTheme.borderColor),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: item.productImage != null
                                      ? Image.network(
                                          item.productImage!,
                                          width: 48,
                                          height: 48,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              _buildPlaceholder(),
                                        )
                                      : _buildPlaceholder(),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.productName,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                      if (item.variantName != null)
                                        Text(
                                          item.variantName!,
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
                          Expanded(
                            child: Text(
                              currencyFormat.format(item.unitPrice),
                              textAlign: TextAlign.right,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              item.quantity.toString(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              currencyFormat.format(item.total),
                              textAlign: TextAlign.right,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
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

  Widget _buildSummaryCard(
      BuildContext context, AdminOrder order, NumberFormat currencyFormat) {
    return _buildCard(
      context,
      title: 'Order Summary',
      icon: LucideIcons.receipt,
      child: Column(
        children: [
          _buildSummaryRow('Subtotal', currencyFormat.format(order.subtotal)),
          if (order.discount > 0)
            _buildSummaryRow(
              'Discount${order.couponCode != null ? ' (${order.couponCode})' : ''}',
              '-${currencyFormat.format(order.discount)}',
              isDiscount: true,
            ),
          _buildSummaryRow('Shipping', currencyFormat.format(order.shipping)),
          _buildSummaryRow('Tax', currencyFormat.format(order.tax)),
          const Divider(),
          _buildSummaryRow(
            'Total',
            currencyFormat.format(order.total),
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {bool isBold = false, bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isDiscount ? AdminTheme.successColor : null,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              fontSize: isBold ? 18 : 14,
              color: isDiscount ? AdminTheme.successColor : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(BuildContext context, AdminOrder order) {
    return _buildCard(
      context,
      title: 'Customer',
      icon: LucideIcons.user,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AdminTheme.primaryColor.withAlpha(20),
                child: Text(
                  _getCustomerInitial(order),
                  style: const TextStyle(
                    color: AdminTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.customerName?.isNotEmpty == true ? order.customerName! : 'Guest',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      order.customerEmail.isNotEmpty ? order.customerEmail : 'No email',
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
          if (order.customerPhone != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(LucideIcons.phone, size: 14),
                const SizedBox(width: 8),
                Text(order.customerPhone!),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAddressCard(
      BuildContext context, String title, ShippingAddress address) {
    return _buildCard(
      context,
      title: title,
      icon: LucideIcons.mapPin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            address.fullName,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(address.formatted),
          if (address.phone != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(LucideIcons.phone, size: 14),
                const SizedBox(width: 8),
                Text(address.phone!),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimelineCard(
      BuildContext context, AdminOrder order, DateFormat dateFormat) {
    return _buildCard(
      context,
      title: 'Order Timeline',
      icon: LucideIcons.history,
      child: Column(
        children: [
          _buildTimelineItem(
            'Order Placed',
            dateFormat.format(order.createdAt),
            isCompleted: true,
            isFirst: true,
          ),
          _buildTimelineItem(
            'Payment Confirmed',
            order.paymentStatus == PaymentStatus.paid
                ? dateFormat.format(order.updatedAt)
                : 'Pending',
            isCompleted: order.paymentStatus == PaymentStatus.paid,
          ),
          _buildTimelineItem(
            'Processing',
            order.status == OrderStatus.processing ||
                    order.status == OrderStatus.shipped ||
                    order.status == OrderStatus.delivered
                ? 'Completed'
                : 'Pending',
            isCompleted: order.status == OrderStatus.processing ||
                order.status == OrderStatus.shipped ||
                order.status == OrderStatus.delivered,
          ),
          _buildTimelineItem(
            'Shipped',
            order.trackingNumber ?? 'Pending',
            isCompleted:
                order.status == OrderStatus.shipped ||
                order.status == OrderStatus.delivered,
          ),
          _buildTimelineItem(
            'Delivered',
            order.status == OrderStatus.delivered
                ? dateFormat.format(order.updatedAt)
                : 'Pending',
            isCompleted: order.status == OrderStatus.delivered,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    String title,
    String subtitle, {
    bool isCompleted = false,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted
                    ? AdminTheme.successColor
                    : AdminTheme.borderColor,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isCompleted
                    ? AdminTheme.successColor
                    : AdminTheme.borderColor,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isCompleted ? null : AdminTheme.textSecondary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: isCompleted
                        ? AdminTheme.textSecondary
                        : AdminTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionsCard(
      BuildContext context, AdminOrder order, WidgetRef ref) {
    return _buildCard(
      context,
      title: 'Actions',
      icon: LucideIcons.settings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (order.notes != null && order.notes!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AdminTheme.backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Notes',
                    style: TextStyle(
                      fontSize: 12,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(order.notes!),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          OutlinedButton.icon(
            onPressed: () => _showAddNotesDialog(context, order, ref),
            icon: const Icon(LucideIcons.stickyNote, size: 16),
            label: const Text('Add Notes'),
          ),
          const SizedBox(height: 8),
          if (!order.status.isCompleted && !order.status.isCancelled)
            OutlinedButton.icon(
              onPressed: () =>
                  _showAddTrackingDialog(context, order, ref),
              icon: const Icon(LucideIcons.truck, size: 16),
              label: const Text('Add Tracking'),
            ),
          const SizedBox(height: 8),
          // Cancel button only shows before shipping
          // Once shipped, order cannot be cancelled
          if (!order.status.isCancelled && 
              !order.status.isShipped && 
              !order.status.isOutForDelivery && 
              !order.status.isDelivered)
            OutlinedButton.icon(
              onPressed: () => _showCancelDialog(context, order, ref),
              icon: const Icon(LucideIcons.xCircle, size: 16),
              label: const Text('Cancel Order'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AdminTheme.errorColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Payment: ${status.label}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  void _showAddNotesDialog(
      BuildContext context, AdminOrder order, WidgetRef ref) {
    final controller = TextEditingController(text: order.notes);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Order Notes'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Add notes about this order...',
            border: OutlineInputBorder(),
          ),
          maxLines: 4,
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
              await ref
                  .read(ordersServiceProvider)
                  .addNotes(order.id, controller.text);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddTrackingDialog(
      BuildContext context, AdminOrder order, WidgetRef ref) {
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
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(
      BuildContext context, AdminOrder order, WidgetRef ref) {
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
              if (context.mounted) {
                context.go('/orders');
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

  String _getCustomerInitial(AdminOrder order) {
    if (order.customerName != null && order.customerName!.isNotEmpty) {
      return order.customerName![0].toUpperCase();
    }
    if (order.customerEmail.isNotEmpty) {
      return order.customerEmail[0].toUpperCase();
    }
    return 'G';
  }
}
