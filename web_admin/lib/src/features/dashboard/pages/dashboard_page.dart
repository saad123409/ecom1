/// Dashboard Page - KPIs, recent orders, and quick actions
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/admin_theme.dart';
import '../../../core/router/admin_router.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/kpi_card.dart';
import '../widgets/recent_orders_table.dart';
import '../widgets/low_stock_alert.dart';
import '../widgets/orders_chart.dart';
import '../../../core/widgets/responsive.dart';

/// Dashboard main page
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kpis = ref.watch(dashboardKPIsProvider);
    final recentOrders = ref.watch(recentOrdersProvider);
    final lowStockProducts = ref.watch(lowStockProductsProvider);

    return Scaffold(
      backgroundColor: AdminTheme.backgroundColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(Responsive.isMobile(context) ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dashboard',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Welcome back! Here\'s what\'s happening today.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AdminTheme.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(LucideIcons.moreVertical),
                  tooltip: 'Actions',
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  offset: const Offset(0, 40),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'add_product',
                      child: Row(
                        children: [
                          Icon(LucideIcons.plus, size: 18),
                          SizedBox(width: 12),
                          Text('Add Product'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'view_orders',
                      child: Row(
                        children: [
                          Icon(LucideIcons.shoppingBag, size: 18),
                          SizedBox(width: 12),
                          Text('View Orders'),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    switch (value) {
                      case 'add_product':
                        context.go(AdminRoutes.products);
                      case 'view_orders':
                        context.go(AdminRoutes.orders);
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 32),

            // KPI Cards
            kpis.when(
              data: (data) => _buildKPIGrid(context, data),
              loading: () => _buildKPIGridLoading(),
              error: (e, _) => _buildKPIGridError(e.toString()),
            ),

            const SizedBox(height: 32),

            // Charts and Low Stock Row
            if (Responsive.isMobileOrTablet(context))
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Orders chart
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AdminTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AdminTheme.borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Orders Overview',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            DropdownButton<String>(
                              value: 'Last 30 days',
                              underline: const SizedBox(),
                              borderRadius: BorderRadius.circular(8),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Last 7 days',
                                  child: Text('Last 7 days'),
                                ),
                                DropdownMenuItem(
                                  value: 'Last 30 days',
                                  child: Text('Last 30 days'),
                                ),
                                DropdownMenuItem(
                                  value: 'Last 90 days',
                                  child: Text('Last 90 days'),
                                ),
                              ],
                              onChanged: (value) {
                                // TODO: Update date range
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const SizedBox(
                          height: 250,
                          child: OrdersChart(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Low stock alerts
                  Container(
                    constraints: const BoxConstraints(maxHeight: 400),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AdminTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AdminTheme.borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Low Stock Alerts',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.go(AdminRoutes.inventory),
                              child: const Text('View All'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        lowStockProducts.when(
                          data: (products) => LowStockAlert(products: products),
                          loading: () => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          error: (e, _) => Center(
                            child: Text('Error: $e'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Orders chart
                  Expanded(
                    flex: 2,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AdminTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AdminTheme.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Orders Overview',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              DropdownButton<String>(
                                value: 'Last 30 days',
                                underline: const SizedBox(),
                                borderRadius: BorderRadius.circular(8),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Last 7 days',
                                    child: Text('Last 7 days'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Last 30 days',
                                    child: Text('Last 30 days'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Last 90 days',
                                    child: Text('Last 90 days'),
                                  ),
                                ],
                                onChanged: (value) {
                                  // TODO: Update date range
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const SizedBox(
                            height: 250,
                            child: OrdersChart(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 24),

                  // Low stock alerts
                  Expanded(
                    flex: 1,
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 400),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AdminTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AdminTheme.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Low Stock Alerts',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              TextButton(
                                onPressed: () => context.go(AdminRoutes.inventory),
                                child: const Text('View All'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: lowStockProducts.when(
                              data: (products) => LowStockAlert(products: products),
                              loading: () => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              error: (e, _) => Center(
                                child: Text('Error: $e'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 32),

            // Recent Orders Table
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AdminTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AdminTheme.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Orders',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      TextButton.icon(
                        onPressed: () => context.go(AdminRoutes.orders),
                        icon: const Icon(LucideIcons.arrowRight, size: 16),
                        label: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  recentOrders.when(
                    data: (orders) => RecentOrdersTable(orders: orders),
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (e, _) => Center(
                      child: Text('Error loading orders: $e'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKPIGrid(BuildContext context, DashboardKPIs kpis) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);

    final cards = [
      KPICard(title: 'Total Revenue', value: currencyFormat.format(kpis.totalRevenue), subtitle: 'Last 30 days', icon: LucideIcons.indianRupee, iconColor: AdminTheme.successColor, trend: kpis.revenueTrend),
      KPICard(title: 'Total Orders', value: kpis.totalOrders.toString(), subtitle: 'Last 30 days', icon: LucideIcons.shoppingBag, iconColor: AdminTheme.infoColor, trend: kpis.ordersTrend),
      KPICard(title: 'Categories', value: kpis.totalCategories.toString(), subtitle: 'Active categories', icon: LucideIcons.folderTree, iconColor: AdminTheme.primaryColor),
      KPICard(title: 'Products', value: kpis.activeProducts.toString(), subtitle: 'Active in catalog', icon: LucideIcons.package, iconColor: AdminTheme.accentColor),
      KPICard(title: 'Low Stock', value: kpis.lowStockCount.toString(), subtitle: 'Need attention', icon: LucideIcons.alertTriangle, iconColor: kpis.lowStockCount > 0 ? AdminTheme.warningColor : AdminTheme.successColor),
    ];

    final columns = isMobile ? 2 : (isTablet ? 3 : 5);
    final cardWidth = isMobile ? (MediaQuery.sizeOf(context).width - 48) / 2 : null;

    if (isMobile || isTablet) {
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: cards.map((card) => SizedBox(
          width: cardWidth ?? (MediaQuery.sizeOf(context).width - 300) / columns,
          child: card,
        )).toList(),
      );
    }
    // Desktop: original Row
    return Row(
      children: [
        Expanded(child: cards[0]),
        const SizedBox(width: 16),
        Expanded(child: cards[1]),
        const SizedBox(width: 16),
        Expanded(child: cards[2]),
        const SizedBox(width: 16),
        Expanded(child: cards[3]),
        const SizedBox(width: 16),
        Expanded(child: cards[4]),
      ],
    );
  }

  Widget _buildKPIGridLoading() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(5, (index) => SizedBox(
            width: isMobile
              ? (constraints.maxWidth - 12) / 2
              : (constraints.maxWidth - (16 * 4)) / 5,
            height: 120,
            child: Container(
              decoration: BoxDecoration(
                color: AdminTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AdminTheme.borderColor),
              ),
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )),
        );
      },
    );
  }

  Widget _buildKPIGridError(String error) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AdminTheme.errorColor.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminTheme.errorColor.withAlpha(50)),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.alertCircle, color: AdminTheme.errorColor),
          const SizedBox(width: 12),
          Text('Failed to load dashboard data: $error'),
        ],
      ),
    );
  }
}
