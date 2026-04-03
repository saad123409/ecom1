/// Order Detail Page - Full order details with timeline
library;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/config/app_constants.dart';
import '../../models/models.dart';
import '../../state/state.dart';

/// Order detail page with timeline, items, and delivery info
class OrderDetailPage extends ConsumerWidget {
  final String orderId;

  const OrderDetailPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Order Details'),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              // TODO: Open help
            },
          ),
        ],
      ),
      body: orderAsync.when(
        data: (order) {
          if (order == null) {
            return _NotFoundState();
          }
          return _OrderDetailContent(order: order);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => _ErrorState(error: e.toString()),
      ),
    );
  }
}

class _OrderDetailContent extends StatelessWidget {
  final Order order;

  const _OrderDetailContent({required this.order});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy hh:mm a');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order Header
          _OrderHeader(order: order),

          const SizedBox(height: 20),

          // Status Timeline
          _StatusTimeline(order: order),

          const SizedBox(height: 20),

          // Delivery Address
          _SectionCard(
            title: 'Delivery Address',
            icon: Icons.location_on_outlined,
            child: _DeliveryAddress(address: order.shippingAddress),
          ),

          const SizedBox(height: 16),

          // Order Items
          _SectionCard(
            title: 'Order Items',
            icon: Icons.shopping_bag_outlined,
            child: Column(
              children: order.items.map((item) => _OrderItemCard(item: item)).toList(),
            ),
          ),

          const SizedBox(height: 16),

          // Payment Summary
          _SectionCard(
            title: 'Payment Summary',
            icon: Icons.receipt_outlined,
            child: _PaymentSummary(order: order),
          ),

          const SizedBox(height: 16),

          // Actions
          _OrderActions(order: order),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _OrderHeader extends StatelessWidget {
  final Order order;

  const _OrderHeader({required this.order});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final statusColor = _getStatusColor(order.status);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${order.orderId.substring(0, 8).toUpperCase()}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Placed on ${dateFormat.format(order.createdAt)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                ),
                child: Text(
                  _getStatusLabel(order.status),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          if (order.expectedDelivery != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.infoColor.withAlpha(26),
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              ),
              child: Row(
                children: [
                  Icon(Icons.local_shipping_outlined, color: AppTheme.infoColor),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estimated Delivery',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.infoColor,
                            ),
                      ),
                      Text(
                        dateFormat.format(order.expectedDelivery!),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppTheme.infoColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppTheme.warningColor;
      case OrderStatus.confirmed:
        return AppTheme.infoColor;
      case OrderStatus.packed:
        return AppTheme.secondaryColor;
      case OrderStatus.shipped:
        return AppTheme.primaryColor;
      case OrderStatus.outForDelivery:
        return AppTheme.accentColor;
      case OrderStatus.delivered:
        return AppTheme.successColor;
      case OrderStatus.cancelled:
        return AppTheme.errorColor;
      case OrderStatus.returned:
        return AppTheme.textTertiary;
    }
  }

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.packed:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
      case OrderStatus.returned:
        return 'Returned';
    }
  }
}

class _StatusTimeline extends StatelessWidget {
  final Order order;

  const _StatusTimeline({required this.order});

  // Timeline steps with 8 days delivery estimate
  // Day 0: Order Placed
  // Day 1-2: Processing  
  // Day 3-4: Shipped
  // Day 6-7: Out for Delivery
  // Day 8: Delivered
  
  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('MMM dd, hh:mm a');
    
    // Generate timeline based on current order status and 8-day delivery
    final events = _generateRealisticTimeline(order);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Timeline',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          ...events.asMap().entries.map((entry) {
            final index = entry.key;
            final event = entry.value;
            final isLast = index == events.length - 1;
            final isCompleted = event['isCompleted'] as bool;
            final isCurrent = event['isCurrent'] as bool;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCompleted
                            ? AppTheme.successColor
                            : isCurrent 
                                ? AppTheme.primaryColor
                                : AppTheme.backgroundColor,
                        border: Border.all(
                          color: isCompleted
                              ? AppTheme.successColor
                              : isCurrent
                                  ? AppTheme.primaryColor
                                  : AppTheme.borderColor,
                          width: isCurrent ? 2 : 1,
                        ),
                      ),
                      child: isCompleted
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            )
                          : isCurrent
                              ? Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 50,
                        color: isCompleted
                            ? AppTheme.successColor
                            : AppTheme.borderColor,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event['title'] as String,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isCompleted || isCurrent
                                    ? AppTheme.textPrimary
                                    : AppTheme.textTertiary,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isCompleted 
                              ? timeFormat.format(event['date'] as DateTime)
                              : 'Expected: ${timeFormat.format(event['date'] as DateTime)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isCompleted 
                                    ? AppTheme.textSecondary
                                    : AppTheme.textTertiary,
                                fontStyle: isCompleted ? FontStyle.normal : FontStyle.italic,
                              ),
                        ),
                        Text(
                          event['description'] as String,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _generateRealisticTimeline(Order order) {
    final orderDate = order.createdAt;
    
    // Map order status to completion level
    // 0 = pending (order placed)
    // 1 = packed (processing)  
    // 2 = shipped
    // 3 = outForDelivery
    // 4 = delivered
    int completedLevel = 0;
    
    switch (order.status) {
      case OrderStatus.pending:
      case OrderStatus.confirmed:
        completedLevel = 0; // Only order placed is done
        break;
      case OrderStatus.packed:
        completedLevel = 1; // Processing is done
        break;
      case OrderStatus.shipped:
        completedLevel = 2; // Shipped is done
        break;
      case OrderStatus.outForDelivery:
        completedLevel = 3; // Out for delivery is done
        break;
      case OrderStatus.delivered:
        completedLevel = 4; // All done
        break;
      default:
        completedLevel = 0;
    }

    // Get actual timestamps from timeline if available
    DateTime? processingDate;
    DateTime? shippedDate;
    DateTime? outForDeliveryDate;
    DateTime? deliveredDate;
    
    for (final event in order.timeline) {
      switch (event.status) {
        case OrderStatus.packed:
          processingDate = event.timestamp;
          break;
        case OrderStatus.shipped:
          shippedDate = event.timestamp;
          break;
        case OrderStatus.outForDelivery:
          outForDeliveryDate = event.timestamp;
          break;
        case OrderStatus.delivered:
          deliveredDate = event.timestamp;
          break;
        default:
          break;
      }
    }

    // 8-day delivery timeline estimates
    // Day 0: Order Placed
    // Day 2: Processing complete
    // Day 4: Shipped
    // Day 7: Out for Delivery
    // Day 8: Delivered
    
    return [
      {
        'title': 'Order Placed',
        'description': 'Your order has been placed successfully',
        'date': orderDate,
        'isCompleted': true, // Always completed once order exists
        'isCurrent': completedLevel == 0,
      },
      {
        'title': 'Processing',
        'description': 'Your order is being prepared',
        'date': processingDate ?? orderDate.add(const Duration(days: 2)),
        'isCompleted': completedLevel >= 1,
        'isCurrent': completedLevel == 1,
      },
      {
        'title': 'Shipped',
        'description': 'Your order has been shipped',
        'date': shippedDate ?? orderDate.add(const Duration(days: 4)),
        'isCompleted': completedLevel >= 2,
        'isCurrent': completedLevel == 2,
      },
      {
        'title': 'Out for Delivery',
        'description': 'Your order is on its way',
        'date': outForDeliveryDate ?? orderDate.add(const Duration(days: 7)),
        'isCompleted': completedLevel >= 3,
        'isCurrent': completedLevel == 3,
      },
      {
        'title': 'Delivered',
        'description': 'Your order has been delivered',
        'date': deliveredDate ?? orderDate.add(const Duration(days: 8)),
        'isCompleted': completedLevel >= 4,
        'isCurrent': completedLevel == 4,
      },
    ];
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, size: 20, color: AppTheme.secondaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppTheme.borderColor),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _DeliveryAddress extends StatelessWidget {
  final Address address;

  const _DeliveryAddress({required this.address});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              address.name,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.secondaryColor.withAlpha(26),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                address.type,
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.secondaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          address.formattedAddress,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
        ),
        ...[
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.phone_outlined, size: 14, color: AppTheme.textSecondary),
            const SizedBox(width: 6),
            Text(
              address.phone,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
      ],
      ],
    );
  }
}

class _OrderItemCard extends StatelessWidget {
  final OrderItem item;

  const _OrderItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
            child: CachedNetworkImage(
              imageUrl: item.imageUrl ?? '',
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: AppTheme.backgroundColor),
              errorWidget: (_, __, ___) => Container(
                color: AppTheme.backgroundColor,
                child: const Icon(Icons.image),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                if (item.variantName != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      item.variantName!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${item.price.toStringAsFixed(0)} × ${item.quantity}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    Text(
                      '₹${item.totalPrice.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentSummary extends StatelessWidget {
  final Order order;

  const _PaymentSummary({required this.order});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SummaryRow(label: 'Subtotal', value: order.subtotal),
        if ((order.discount ?? 0) > 0)
          _SummaryRow(
            label: 'Discount',
            value: order.discount ?? 0,
            isDiscount: true,
          ),
        _SummaryRow(label: 'Shipping', value: order.shippingCost),
        const Divider(height: 20),
        _SummaryRow(label: 'Total', value: order.totalAmount, isTotal: true),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(
              order.paymentStatus == PaymentStatus.completed
                  ? Icons.check_circle
                  : Icons.schedule,
              size: 16,
              color: order.paymentStatus == PaymentStatus.completed
                  ? AppTheme.successColor
                  : AppTheme.warningColor,
            ),
            const SizedBox(width: 6),
            Text(
              order.paymentStatus == PaymentStatus.completed
                  ? 'Payment Complete'
                  : 'Payment ${order.razorpayPaymentId != null ? "razorpay" : "cod" == 'cod' ? '(COD)' : 'Pending'}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: order.paymentStatus == PaymentStatus.completed
                        ? AppTheme.successColor
                        : AppTheme.warningColor,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isDiscount;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isDiscount = false,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    )
                : Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
          ),
          Text(
            isDiscount
                ? '-₹${value.toStringAsFixed(0)}'
                : '₹${value.toStringAsFixed(0)}',
            style: isTotal
                ? Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    )
                : Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDiscount ? AppTheme.successColor : null,
                    ),
          ),
        ],
      ),
    );
  }
}

class _OrderActions extends StatelessWidget {
  final Order order;

  const _OrderActions({required this.order});

  @override
  Widget build(BuildContext context) {
    // Order can be cancelled only before shipping
    // Once shipped, cancel button won't show
    final canCancel = order.status == OrderStatus.pending ||
        order.status == OrderStatus.confirmed ||
        order.status == OrderStatus.packed;
    final canReturn = order.status == OrderStatus.delivered;
    final canTrack = order.status == OrderStatus.shipped ||
        order.status == OrderStatus.outForDelivery;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canTrack)
            ElevatedButton.icon(
              onPressed: () {
                // TODO: Track order
              },
              icon: const Icon(Icons.location_on_outlined),
              label: const Text('Track Order'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          if (canCancel) ...[
            if (canTrack) const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                _showCancelDialog(context);
              },
              icon: Icon(Icons.cancel_outlined, color: AppTheme.errorColor),
              label: Text(
                'Cancel Order',
                style: TextStyle(color: AppTheme.errorColor),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: AppTheme.errorColor),
              ),
            ),
          ],
          if (canReturn) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                // TODO: Return order
              },
              icon: const Icon(Icons.assignment_return_outlined),
              label: const Text('Return Order'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              // TODO: Contact support
            },
            icon: const Icon(Icons.support_agent_outlined),
            label: const Text('Need Help?'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Order'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: Cancel order
            },
            child: Text(
              'Yes, Cancel',
              style: TextStyle(color: AppTheme.errorColor),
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 80,
            color: AppTheme.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'Order not found',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Go Back'),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String error;

  const _ErrorState({required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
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
        ],
      ),
    );
  }
}
