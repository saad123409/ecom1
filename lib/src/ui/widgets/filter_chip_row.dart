/// Filter Chip Row Widget - Horizontal scrolling filter chips
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Filter chip data model
class FilterChipData {
  final String id;
  final String label;
  final IconData? icon;
  final bool isSelected;

  const FilterChipData({
    required this.id,
    required this.label,
    this.icon,
    this.isSelected = false,
  });

  FilterChipData copyWith({bool? isSelected}) {
    return FilterChipData(
      id: id,
      label: label,
      icon: icon,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

/// Horizontal scrolling filter chip row
class FilterChipRow extends StatelessWidget {
  final List<FilterChipData> chips;
  final ValueChanged<FilterChipData> onChipSelected;
  final bool singleSelect;
  final EdgeInsetsGeometry? padding;

  const FilterChipRow({
    super.key,
    required this.chips,
    required this.onChipSelected,
    this.singleSelect = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: chips
            .map((chip) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _FilterChipItem(
                    chip: chip,
                    onTap: () => onChipSelected(chip),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final FilterChipData chip;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.chip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      selected: chip.isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (chip.icon != null) ...[
            Icon(
              chip.icon,
              size: 16,
              color: chip.isSelected ? Colors.white : AppTheme.textSecondary,
            ),
            const SizedBox(width: 6),
          ],
          Text(chip.label),
        ],
      ),
      onSelected: (_) => onTap(),
      selectedColor: AppTheme.primaryColor,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: chip.isSelected ? Colors.white : AppTheme.textPrimary,
        fontWeight: chip.isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
      backgroundColor: AppTheme.backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        side: BorderSide(
          color: chip.isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
        ),
      ),
    );
  }
}

/// Sort options dropdown
class SortOptionsWidget extends StatelessWidget {
  final String selectedSort;
  final ValueChanged<String> onSortChanged;

  const SortOptionsWidget({
    super.key,
    required this.selectedSort,
    required this.onSortChanged,
  });

  static const List<Map<String, String>> sortOptions = [
    {'id': 'newest', 'label': 'Newest First'},
    {'id': 'price_low', 'label': 'Price: Low to High'},
    {'id': 'price_high', 'label': 'Price: High to Low'},
    {'id': 'popularity', 'label': 'Most Popular'},
  ];

  @override
  Widget build(BuildContext context) {
    final selected = sortOptions.firstWhere(
      (o) => o['id'] == selectedSort,
      orElse: () => sortOptions.first,
    );

    return PopupMenuButton<String>(
      onSelected: onSortChanged,
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.borderColor),
          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sort, size: 18),
            const SizedBox(width: 6),
            Text(
              selected['label']!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, size: 18),
          ],
        ),
      ),
      itemBuilder: (context) => sortOptions
          .map((option) => PopupMenuItem<String>(
                value: option['id']!,
                child: Row(
                  children: [
                    if (option['id'] == selectedSort)
                      const Icon(Icons.check, size: 18, color: AppTheme.primaryColor)
                    else
                      const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    Text(option['label']!),
                  ],
                ),
              ))
          .toList(),
    );
  }
}

/// Category filter chips
class CategoryFilterChips extends StatelessWidget {
  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;

  const CategoryFilterChips({
    super.key,
    required this.categories,
    this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final chips = [
      FilterChipData(
        id: 'all',
        label: 'All',
        isSelected: selectedCategory == null,
      ),
      ...categories.map((cat) => FilterChipData(
            id: cat,
            label: cat,
            isSelected: selectedCategory == cat,
          )),
    ];

    return FilterChipRow(
      chips: chips,
      onChipSelected: (chip) {
        if (chip.id == 'all') {
          onCategorySelected(null);
        } else {
          onCategorySelected(chip.id);
        }
      },
    );
  }
}

/// Price range filter
class PriceRangeFilter extends StatefulWidget {
  final double minPrice;
  final double maxPrice;
  final double? selectedMin;
  final double? selectedMax;
  final ValueChanged<RangeValues> onChanged;

  const PriceRangeFilter({
    super.key,
    this.minPrice = 0,
    this.maxPrice = 10000,
    this.selectedMin,
    this.selectedMax,
    required this.onChanged,
  });

  @override
  State<PriceRangeFilter> createState() => _PriceRangeFilterState();
}

class _PriceRangeFilterState extends State<PriceRangeFilter> {
  late RangeValues _currentRange;

  @override
  void initState() {
    super.initState();
    _currentRange = RangeValues(
      widget.selectedMin ?? widget.minPrice,
      widget.selectedMax ?? widget.maxPrice,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Price Range',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '₹${_currentRange.start.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            Text(
              '₹${_currentRange.end.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        RangeSlider(
          values: _currentRange,
          min: widget.minPrice,
          max: widget.maxPrice,
          divisions: 100,
          activeColor: AppTheme.primaryColor,
          inactiveColor: AppTheme.borderColor,
          onChanged: (values) {
            setState(() {
              _currentRange = values;
            });
          },
          onChangeEnd: widget.onChanged,
        ),
      ],
    );
  }
}
