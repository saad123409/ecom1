import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_provider.dart';
import 'package:intl/intl.dart';

class OrdersChart extends ConsumerWidget {
  final int days;

  const OrdersChart({
    super.key,
    this.days = 7,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersData = ref.watch(ordersPerDayProvider);
    
    return ordersData.when(
      data: (data) => _buildChart(context, data),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildChart(BuildContext context, List<({DateTime date, int count, double revenue})> data) {
    // Take only the last `days` entries
    final recentData = data.length > days ? data.sublist(data.length - days) : data;
    
    final maxOrders = recentData.fold(0, (max, item) => item.count > max ? item.count : max);
    final totalOrders = recentData.fold(0, (sum, item) => sum + item.count);
    final totalRevenue = recentData.fold(0.0, (sum, item) => sum + item.revenue);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Last $days Days',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: recentData.map((item) {
              final percentage = maxOrders > 0 ? item.count / maxOrders : 0.0;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        item.count.toString(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Flexible(
                        child: FractionallySizedBox(
                          heightFactor: percentage > 0 ? percentage : 0.02,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        DateFormat('dd').format(item.date),
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryItem(
              context,
              'Total Orders',
              totalOrders.toString(),
              Icons.shopping_cart,
            ),
            _buildSummaryItem(
              context,
              'Total Revenue',
              '₹${totalRevenue.toStringAsFixed(0)}',
              Icons.attach_money,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
