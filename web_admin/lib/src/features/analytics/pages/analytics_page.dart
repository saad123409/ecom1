/// Analytics Page
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/admin_theme.dart';
import '../../../core/widgets/responsive.dart';

/// Date range filter for analytics
enum DateRange { today, week, month, quarter, year, custom }

/// Analytics date range provider
final analyticsDateRangeProvider = StateProvider<DateRange>((ref) {
  return DateRange.month;
});

/// Analytics page with charts and insights
class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRange = ref.watch(analyticsDateRangeProvider);
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AdminTheme.backgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(context, selectedRange, ref),
            const SizedBox(height: 24),

            // KPI Cards
            _buildKPICards(context, currencyFormat),
            const SizedBox(height: 24),

            // Charts row
            if (Responsive.isMobileOrTablet(context))
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRevenueChart(context),
                  const SizedBox(height: 24),
                  _buildCategoryPieChart(context),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildRevenueChart(context),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildCategoryPieChart(context),
                  ),
                ],
              ),
            const SizedBox(height: 24),

            // Orders and Customers charts
            if (Responsive.isMobileOrTablet(context))
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrdersChart(context),
                  const SizedBox(height: 24),
                  _buildTopProductsCard(context),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildOrdersChart(context),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildTopProductsCard(context),
                  ),
                ],
              ),
            const SizedBox(height: 24),

            // Traffic and conversion
            if (Responsive.isMobileOrTablet(context))
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildConversionFunnelCard(context),
                  const SizedBox(height: 24),
                  _buildCustomerInsightsCard(context),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildConversionFunnelCard(context),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildCustomerInsightsCard(context),
                  ),
                ],
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, DateRange selectedRange, WidgetRef ref) {
    final titleColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Analytics',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Track your store performance',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AdminTheme.textSecondary,
              ),
        ),
      ],
    );

    final segmentedButton = SegmentedButton<DateRange>(
      segments: const [
        ButtonSegment(value: DateRange.today, label: Text('Today')),
        ButtonSegment(value: DateRange.week, label: Text('Week')),
        ButtonSegment(value: DateRange.month, label: Text('Month')),
        ButtonSegment(value: DateRange.quarter, label: Text('Quarter')),
        ButtonSegment(value: DateRange.year, label: Text('Year')),
      ],
      selected: {selectedRange},
      onSelectionChanged: (selection) {
        ref.read(analyticsDateRangeProvider.notifier).state =
            selection.first;
      },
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
      ],
      onSelected: (value) {
        switch (value) {
          case 'export':
            // TODO: Export analytics
            break;
        }
      },
    );

    if (Responsive.isMobileOrTablet(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: titleColumn),
              moreMenu,
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: segmentedButton,
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: titleColumn),
        Row(
          children: [
            segmentedButton,
            const SizedBox(width: 8),
            moreMenu,
          ],
        ),
      ],
    );
  }

  Widget _buildKPICards(BuildContext context, NumberFormat currencyFormat) {
    final revenueCard = _buildKPICard(
      title: 'Total Revenue',
      value: currencyFormat.format(125450.00),
      change: 12.5,
      icon: LucideIcons.dollarSign,
      color: AdminTheme.successColor,
    );
    final ordersCard = _buildKPICard(
      title: 'Total Orders',
      value: '1,234',
      change: 8.2,
      icon: LucideIcons.shoppingCart,
      color: AdminTheme.primaryColor,
    );
    final conversionCard = _buildKPICard(
      title: 'Conversion Rate',
      value: '3.2%',
      change: -0.5,
      icon: LucideIcons.percent,
      color: AdminTheme.warningColor,
    );
    final avgOrderCard = _buildKPICard(
      title: 'Avg. Order Value',
      value: currencyFormat.format(101.67),
      change: 5.3,
      icon: LucideIcons.trendingUp,
      color: AdminTheme.primaryColor,
    );

    if (Responsive.isMobileOrTablet(context)) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = (constraints.maxWidth - 16) / 2;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(width: cardWidth, child: revenueCard),
              SizedBox(width: cardWidth, child: ordersCard),
              SizedBox(width: cardWidth, child: conversionCard),
              SizedBox(width: cardWidth, child: avgOrderCard),
            ],
          );
        },
      );
    }

    return Row(
      children: [
        Expanded(child: revenueCard),
        const SizedBox(width: 16),
        Expanded(child: ordersCard),
        const SizedBox(width: 16),
        Expanded(child: conversionCard),
        const SizedBox(width: 16),
        Expanded(child: avgOrderCard),
      ],
    );
  }

  Widget _buildKPICard({
    required String title,
    required String value,
    required double change,
    required IconData icon,
    required Color color,
  }) {
    final isPositive = change >= 0;

    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive
                      ? AdminTheme.successColor.withAlpha(20)
                      : AdminTheme.errorColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPositive
                          ? LucideIcons.trendingUp
                          : LucideIcons.trendingDown,
                      size: 14,
                      color: isPositive
                          ? AdminTheme.successColor
                          : AdminTheme.errorColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${isPositive ? '+' : ''}${change.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isPositive
                            ? AdminTheme.successColor
                            : AdminTheme.errorColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: AdminTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueChart(BuildContext context) {
    return _buildChartCard(
      context,
      title: 'Revenue Over Time',
      icon: LucideIcons.lineChart,
      child: SizedBox(
        height: 300,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 5000,
              getDrawingHorizontalLine: (value) => const FlLine(
                color: AdminTheme.borderColor,
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      '₹${(value / 1000).toStringAsFixed(0)}K',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AdminTheme.textSecondary,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final labels = [
                      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
                    ];
                    if (value.toInt() >= 0 && value.toInt() < labels.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          labels[value.toInt()],
                          style: const TextStyle(
                            fontSize: 12,
                            color: AdminTheme.textSecondary,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: const [
                  FlSpot(0, 8000),
                  FlSpot(1, 12000),
                  FlSpot(2, 10500),
                  FlSpot(3, 15000),
                  FlSpot(4, 14000),
                  FlSpot(5, 18000),
                  FlSpot(6, 16500),
                  FlSpot(7, 20000),
                  FlSpot(8, 19000),
                  FlSpot(9, 22000),
                  FlSpot(10, 21000),
                  FlSpot(11, 25000),
                ],
                isCurved: true,
                color: AdminTheme.primaryColor,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: AdminTheme.primaryColor.withAlpha(30),
                ),
              ),
            ],
            minY: 0,
            maxY: 30000,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryPieChart(BuildContext context) {
    return _buildChartCard(
      context,
      title: 'Sales by Category',
      icon: LucideIcons.pieChart,
      child: SizedBox(
        height: 300,
        child: Column(
          children: [
            Expanded(
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: [
                    PieChartSectionData(
                      value: 35,
                      title: '35%',
                      color: AdminTheme.primaryColor,
                      radius: 60,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    PieChartSectionData(
                      value: 25,
                      title: '25%',
                      color: AdminTheme.successColor,
                      radius: 60,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    PieChartSectionData(
                      value: 20,
                      title: '20%',
                      color: AdminTheme.warningColor,
                      radius: 60,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    PieChartSectionData(
                      value: 20,
                      title: '20%',
                      color: AdminTheme.errorColor,
                      radius: 60,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildLegendItem('Electronics', AdminTheme.primaryColor),
                _buildLegendItem('Clothing', AdminTheme.successColor),
                _buildLegendItem('Accessories', AdminTheme.warningColor),
                _buildLegendItem('Others', AdminTheme.errorColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildOrdersChart(BuildContext context) {
    return _buildChartCard(
      context,
      title: 'Orders Over Time',
      icon: LucideIcons.barChart,
      child: SizedBox(
        height: 250,
        child: BarChart(
          BarChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 20,
              getDrawingHorizontalLine: (value) => const FlLine(
                color: AdminTheme.borderColor,
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      value.toInt().toString(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AdminTheme.textSecondary,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                    if (value.toInt() >= 0 && value.toInt() < labels.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          labels[value.toInt()],
                          style: const TextStyle(
                            fontSize: 12,
                            color: AdminTheme.textSecondary,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            barGroups: [
              _makeBarGroup(0, 45),
              _makeBarGroup(1, 62),
              _makeBarGroup(2, 55),
              _makeBarGroup(3, 78),
              _makeBarGroup(4, 85),
              _makeBarGroup(5, 120),
              _makeBarGroup(6, 95),
            ],
            maxY: 140,
          ),
        ),
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: AdminTheme.primaryColor,
          width: 20,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ],
    );
  }

  Widget _buildTopProductsCard(BuildContext context) {
    final products = [
      ('iPhone 15 Pro', 245, 12450.00),
      ('MacBook Air M2', 128, 89600.00),
      ('AirPods Pro', 312, 7800.00),
      ('iPad Pro 12.9"', 89, 62300.00),
      ('Apple Watch Series 9', 156, 62400.00),
    ];

    return _buildChartCard(
      context,
      title: 'Top Selling Products',
      icon: LucideIcons.trophy,
      child: Column(
        children: products.asMap().entries.map((entry) {
          final index = entry.key;
          final product = entry.value;
          final (name, sales, revenue) = product;

          return Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: index < products.length - 1
                      ? AdminTheme.borderColor
                      : Colors.transparent,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: index < 3
                        ? AdminTheme.primaryColor.withAlpha(20)
                        : AdminTheme.backgroundColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: index < 3
                            ? AdminTheme.primaryColor
                            : AdminTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '$sales sold',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AdminTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '₹${NumberFormat('#,##0').format(revenue)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildConversionFunnelCard(BuildContext context) {
    final stages = [
      ('Visitors', 10000, 1.0),
      ('Product Views', 6500, 0.65),
      ('Add to Cart', 2100, 0.21),
      ('Checkout', 980, 0.098),
      ('Purchase', 450, 0.045),
    ];

    return _buildChartCard(
      context,
      title: 'Conversion Funnel',
      icon: LucideIcons.gitMerge,
      child: Column(
        children: stages.asMap().entries.map((entry) {
          final index = entry.key;
          final stage = entry.value;
          final (name, count, percentage) = stage;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name),
                    Text(
                      NumberFormat('#,##0').format(count),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Stack(
                  children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: AdminTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: percentage,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: Color.lerp(
                            AdminTheme.primaryColor,
                            AdminTheme.successColor,
                            index / (stages.length - 1),
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
                if (index < stages.length - 1)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${((stages[index + 1].$2 / count) * 100).toStringAsFixed(1)}% conversion',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AdminTheme.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCustomerInsightsCard(BuildContext context) {
    return _buildChartCard(
      context,
      title: 'Customer Insights',
      icon: LucideIcons.users,
      child: Column(
        children: [
          _buildInsightRow(
            'New Customers',
            '156',
            '+12%',
            true,
          ),
          const Divider(),
          _buildInsightRow(
            'Returning Customers',
            '89',
            '+5%',
            true,
          ),
          const Divider(),
          _buildInsightRow(
            'Avg. Customer LTV',
            '₹245',
            '+8%',
            true,
          ),
          const Divider(),
          _buildInsightRow(
            'Churn Rate',
            '4.2%',
            '-1.5%',
            true,
          ),
          const Divider(),
          _buildInsightRow(
            'NPS Score',
            '72',
            '+3',
            true,
          ),
        ],
      ),
    );
  }

  Widget _buildInsightRow(
      String label, String value, String change, bool isPositive) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AdminTheme.textSecondary),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isPositive
                  ? AdminTheme.successColor.withAlpha(20)
                  : AdminTheme.errorColor.withAlpha(20),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              change,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color:
                    isPositive ? AdminTheme.successColor : AdminTheme.errorColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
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
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}
