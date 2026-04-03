/// Categories Management Page
library;

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/admin_theme.dart';
import '../../../core/widgets/responsive.dart';
import '../models/admin_category.dart';
import '../providers/categories_provider.dart';

/// Categories management page
class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  final _searchController = TextEditingController();
  String _viewFilter = 'all'; // all, parents, special

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(adminCategoriesProvider);
    final statsAsync = ref.watch(categoryStatsProvider);
    final search = ref.watch(categorySearchProvider);
    final expanded = ref.watch(expandedCategoriesProvider);

    return Scaffold(
      backgroundColor: AdminTheme.backgroundColor,
      body: Padding(
        padding: EdgeInsets.all(Responsive.isMobile(context) ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(context),
            const SizedBox(height: 20),

            // Stats
            statsAsync.when(
              data: (stats) => _buildStats(stats),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 20),

            // Search + filter bar
            _buildSearchBar(search),
            const SizedBox(height: 20),

            // Category tree
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AdminTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AdminTheme.borderColor),
                ),
                child: categoriesAsync.when(
                  data: (categories) =>
                      _buildCategoryTree(categories, search, expanded),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) =>
                      Center(child: Text('Error: $e')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────── HEADER ────────────────

  Widget _buildHeader(BuildContext context) {
    final titleColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categories',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Organize your product catalog',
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
          value: 'toggle',
          child: Row(
            children: [
              Icon(LucideIcons.unfoldVertical, size: 18),
              SizedBox(width: 12),
              Text('Toggle All'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'add',
          child: Row(
            children: [
              Icon(LucideIcons.plus, size: 18),
              SizedBox(width: 12),
              Text('Add Category'),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'toggle':
            _expandCollapseAll();
          case 'add':
            _showCategoryDialog();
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

  // ──────────────── STATS ────────────────

  Widget _buildStats(CategoryStats stats) {
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);

    final cards = [
      _statCard('Total', stats.total, LucideIcons.layoutGrid),
      _statCard('Parent', stats.parents, LucideIcons.folder,
          color: AdminTheme.secondaryColor),
      _statCard('Sub', stats.subcategories, LucideIcons.folderTree,
          color: AdminTheme.infoColor),
      _statCard('Special', stats.special, LucideIcons.sparkles,
          color: AdminTheme.warningColor),
      _statCard('Active', stats.active, LucideIcons.checkCircle,
          color: AdminTheme.successColor),
      _statCard('Inactive', stats.inactive, LucideIcons.xCircle,
          color: AdminTheme.errorColor),
    ];

    if (isMobile || isTablet) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final crossCount = isMobile ? 2 : 3;
          final spacing = 12.0;
          final cardWidth =
              (constraints.maxWidth - spacing * (crossCount - 1)) / crossCount;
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
          .expand((card) => [
                Expanded(child: card),
                const SizedBox(width: 12),
              ])
          .toList()
        ..removeLast(),
    );
  }

  Widget _statCard(String label, int value, IconData icon, {Color? color}) {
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
                      fontSize: 18, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: const TextStyle(
                      fontSize: 12, color: AdminTheme.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────── SEARCH ────────────────

  Widget _buildSearchBar(String search) {
    final isMobile = Responsive.isMobile(context);

    final searchField = TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search categories...',
        prefixIcon: const Icon(LucideIcons.search, size: 18),
        suffixIcon: search.isNotEmpty
            ? IconButton(
                icon: const Icon(LucideIcons.x, size: 16),
                onPressed: () {
                  _searchController.clear();
                  ref.read(categorySearchProvider.notifier).state = '';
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
      onChanged: (v) =>
          ref.read(categorySearchProvider.notifier).state = v,
    );

    final filterChips = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _filterChip('All', 'all'),
        _filterChip('Parents', 'parents'),
        _filterChip('Special', 'special'),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          searchField,
          const SizedBox(height: 12),
          filterChips,
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: searchField),
        const SizedBox(width: 12),
        filterChips,
      ],
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = _viewFilter == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _viewFilter = value),
      selectedColor: AdminTheme.secondaryColor.withAlpha(30),
      checkmarkColor: AdminTheme.secondaryColor,
    );
  }

  // ──────────────── TREE VIEW ────────────────

  Widget _buildCategoryTree(
    List<AdminCategory> allCategories,
    String search,
    Set<String> expanded,
  ) {
    // Filter
    var filtered = allCategories;
    if (search.isNotEmpty) {
      final q = search.toLowerCase();
      filtered = filtered
          .where((c) =>
              c.name.toLowerCase().contains(q) ||
              c.description.toLowerCase().contains(q) ||
              c.slug.toLowerCase().contains(q))
          .toList();
    }

    // Separate by view filter
    List<AdminCategory> parents;
    if (_viewFilter == 'special') {
      parents = filtered.where((c) => c.isSpecial && c.isParent).toList();
    } else if (_viewFilter == 'parents') {
      parents = filtered.where((c) => c.isParent && !c.isSpecial).toList();
    } else {
      parents = filtered.where((c) => c.isParent).toList();
    }

    // If searching, also show matching subs as top-level items
    List<AdminCategory> matchingSubs = [];
    if (search.isNotEmpty) {
      final parentIds = parents.map((p) => p.id).toSet();
      matchingSubs = filtered
          .where((c) => !c.isParent && !parentIds.contains(c.id))
          .toList();
    }

    if (parents.isEmpty && matchingSubs.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: parents.length + matchingSubs.length,
      itemBuilder: (context, index) {
        if (index < parents.length) {
          final parent = parents[index];
          final subs = allCategories
              .where((c) => c.parentId == parent.id)
              .toList()
            ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
          final isExpanded = expanded.contains(parent.id);

          return _buildParentTile(parent, subs, isExpanded);
        } else {
          final sub = matchingSubs[index - parents.length];
          // Find parent name
          final parentName = allCategories
              .where((c) => c.id == sub.parentId)
              .map((c) => c.name)
              .firstOrNull;
          return _buildSubTile(sub, parentLabel: parentName);
        }
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.folderOpen, size: 64,
              color: AdminTheme.textMuted),
          const SizedBox(height: 16),
          Text(
            'No categories found',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AdminTheme.textSecondary,
                ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _showCategoryDialog(),
            icon: const Icon(LucideIcons.plus, size: 16),
            label: const Text('Add Category'),
          ),
        ],
      ),
    );
  }

  // ──────────────── PARENT TILE ────────────────

  Widget _buildParentTile(
    AdminCategory parent,
    List<AdminCategory> subs,
    bool isExpanded,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          // Parent row
          Container(
            decoration: BoxDecoration(
              color: isExpanded
                  ? AdminTheme.secondaryColor.withAlpha(8)
                  : AdminTheme.backgroundColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isExpanded
                    ? AdminTheme.secondaryColor.withAlpha(40)
                    : AdminTheme.borderColor,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: subs.isNotEmpty ? () => _toggleExpand(parent.id) : null,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // Expand icon
                      if (subs.isNotEmpty)
                        Icon(
                          isExpanded
                              ? LucideIcons.chevronDown
                              : LucideIcons.chevronRight,
                          size: 18,
                          color: AdminTheme.textSecondary,
                        )
                      else
                        const SizedBox(width: 18),
                      const SizedBox(width: 8),

                      // Image or icon
                      _categoryAvatar(parent),
                      const SizedBox(width: 12),

                      // Name & meta
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    parent.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (parent.isSpecial) ...[
                                  const SizedBox(width: 8),
                                  _badge('Special', AdminTheme.warningColor),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${subs.length} subcategories • ${parent.productCount} products',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AdminTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Status
                      _activeToggle(parent),
                      const SizedBox(width: 12),

                      // Actions
                      _actionButtons(parent, isParent: true),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Subcategories
          if (isExpanded && subs.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 32, top: 4),
              child: Column(
                children: [
                  ...subs.map((sub) => _buildSubTile(sub)),
                  // Add subcategory button
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Semantics(
                      button: true,
                      label: 'Add Subcategory',
                      child: InkWell(
                        onTap: () =>
                            _showCategoryDialog(parentId: parent.id),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AdminTheme.borderColor,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(LucideIcons.plus,
                                  size: 14,
                                  color: AdminTheme.secondaryColor),
                              SizedBox(width: 6),
                              Text(
                                'Add Subcategory',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AdminTheme.secondaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ──────────────── SUB TILE ────────────────

  Widget _buildSubTile(AdminCategory sub, {String? parentLabel}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Container(
        decoration: BoxDecoration(
          color: AdminTheme.surfaceColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AdminTheme.borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              // Indent marker
              Container(
                width: 2,
                height: 28,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: AdminTheme.borderColor,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),

              _categoryAvatar(sub, size: 32),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sub.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (parentLabel != null)
                      Text(
                        'in $parentLabel',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AdminTheme.textMuted,
                        ),
                      )
                    else
                      Text(
                        '${sub.productCount} products',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AdminTheme.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),

              _activeToggle(sub),
              const SizedBox(width: 8),
              _actionButtons(sub, isParent: false),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────── SHARED WIDGETS ────────────────

  Widget _categoryAvatar(AdminCategory cat, {double size = 40}) {
    if (cat.imageUrl != null && cat.imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          cat.imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _iconAvatar(cat, size),
        ),
      );
    }
    return _iconAvatar(cat, size);
  }

  Widget _iconAvatar(AdminCategory cat, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cat.isSpecial
            ? AdminTheme.warningColor.withAlpha(20)
            : AdminTheme.secondaryColor.withAlpha(15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        cat.isSpecial ? LucideIcons.sparkles : LucideIcons.folder,
        size: size * 0.45,
        color: cat.isSpecial
            ? AdminTheme.warningColor
            : AdminTheme.secondaryColor,
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: color),
      ),
    );
  }

  Widget _activeToggle(AdminCategory cat) {
    return Semantics(
      button: true,
      label: '${cat.name} ${cat.isActive ? "Active" : "Inactive"} toggle',
      toggled: cat.isActive,
      child: Tooltip(
        message: cat.isActive ? 'Active – click to deactivate' : 'Inactive – click to activate',
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            try {
              await ref
                  .read(categoriesServiceProvider)
                  .toggleActive(cat.id, !cat.isActive);
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cat.isActive
                  ? AdminTheme.successColor.withAlpha(20)
                  : AdminTheme.textMuted.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              cat.isActive ? 'Active' : 'Inactive',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: cat.isActive
                    ? AdminTheme.successColor
                    : AdminTheme.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionButtons(AdminCategory cat, {required bool isParent}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isParent)
          IconButton(
            icon: const Icon(LucideIcons.plus, size: 16),
            tooltip: 'Add Subcategory',
            onPressed: () => _showCategoryDialog(parentId: cat.id),
            visualDensity: VisualDensity.compact,
          ),
        IconButton(
          icon: const Icon(LucideIcons.edit, size: 16),
          tooltip: 'Edit',
          onPressed: () => _showCategoryDialog(existing: cat),
          visualDensity: VisualDensity.compact,
        ),
        IconButton(
          icon: const Icon(LucideIcons.trash2, size: 16),
          tooltip: 'Delete',
          color: AdminTheme.errorColor,
          onPressed: () => _showDeleteDialog(cat, isParent: isParent),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  // ──────────────── EXPAND / COLLAPSE ────────────────

  void _toggleExpand(String id) {
    final current = ref.read(expandedCategoriesProvider);
    if (current.contains(id)) {
      ref.read(expandedCategoriesProvider.notifier).state =
          {...current}..remove(id);
    } else {
      ref.read(expandedCategoriesProvider.notifier).state = {...current, id};
    }
  }

  void _expandCollapseAll() {
    final current = ref.read(expandedCategoriesProvider);
    final cats = ref.read(adminCategoriesProvider).valueOrNull ?? [];
    final parentIds = cats.where((c) => c.isParent).map((c) => c.id).toSet();

    if (current.length == parentIds.length) {
      ref.read(expandedCategoriesProvider.notifier).state = {};
    } else {
      ref.read(expandedCategoriesProvider.notifier).state = parentIds;
    }
  }

  // ──────────────── DELETE DIALOG ────────────────

  void _showDeleteDialog(AdminCategory cat, {required bool isParent}) {
    final messenger = ScaffoldMessenger.of(context);
    final subs = isParent
        ? (ref.read(adminCategoriesProvider).valueOrNull ?? [])
            .where((c) => c.parentId == cat.id)
            .length
        : 0;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
          isParent && subs > 0
              ? 'Delete "${cat.name}" and its $subs subcategories? This cannot be undone.'
              : 'Delete "${cat.name}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(categoriesServiceProvider).delete(cat.id);
                messenger.showSnackBar(
                  SnackBar(content: Text('"${cat.name}" deleted')),
                );
              } catch (e) {
                messenger.showSnackBar(
                  SnackBar(content: Text('Error deleting: $e')),
                );
              }
            },
            style:
                FilledButton.styleFrom(backgroundColor: AdminTheme.errorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ──────────────── ADD / EDIT DIALOG ────────────────

  void _showCategoryDialog({AdminCategory? existing, String? parentId}) {
    showDialog(
      context: context,
      builder: (ctx) => _CategoryFormDialog(
        existing: existing,
        parentId: parentId ?? existing?.parentId,
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════
//  CATEGORY FORM DIALOG
// ═════════════════════════════════════════════════════════

class _CategoryFormDialog extends ConsumerStatefulWidget {
  final AdminCategory? existing;
  final String? parentId;

  const _CategoryFormDialog({this.existing, this.parentId});

  @override
  ConsumerState<_CategoryFormDialog> createState() =>
      _CategoryFormDialogState();
}

class _CategoryFormDialogState extends ConsumerState<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _slugCtrl;
  late bool _isActive;
  late bool _isSpecial;
  String? _parentId;
  String? _imageUrl;
  Uint8List? _pickedImageBytes;
  String? _pickedImageName;
  bool _saving = false;
  bool _autoSlug = true;

  bool get isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _slugCtrl = TextEditingController(text: e?.slug ?? '');
    _isActive = e?.isActive ?? true;
    _isSpecial = e?.isSpecial ?? false;
    _parentId = widget.parentId;
    _imageUrl = e?.imageUrl;
    _autoSlug = e == null; // auto-slug only for new categories
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _slugCtrl.dispose();
    super.dispose();
  }

  String _toSlug(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
        .replaceAll(RegExp(r'[\s]+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final allCategories = ref.watch(adminCategoriesProvider).valueOrNull ?? [];
    final parents = allCategories.where((c) => c.isParent).toList();

    return AlertDialog(
      title: Text(isEditing ? 'Edit Category' : 'Add Category'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Name
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Name *',
                    hintText: 'e.g. Kitchen & Dining',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                  onChanged: (v) {
                    if (_autoSlug) {
                      _slugCtrl.text = _toSlug(v);
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Slug
                TextFormField(
                  controller: _slugCtrl,
                  decoration: InputDecoration(
                    labelText: 'Slug',
                    hintText: 'auto-generated',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _autoSlug ? LucideIcons.link : LucideIcons.unlink,
                        size: 16,
                      ),
                      tooltip:
                          _autoSlug ? 'Auto-slug on' : 'Auto-slug off',
                      onPressed: () =>
                          setState(() => _autoSlug = !_autoSlug),
                    ),
                  ),
                  onChanged: (_) {
                    if (_autoSlug) setState(() => _autoSlug = false);
                  },
                ),
                const SizedBox(height: 16),

                // Description
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Short description (optional)',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),

                // Parent dropdown
                DropdownButtonFormField<String?>(
                  initialValue: _parentId,
                  decoration: const InputDecoration(
                    labelText: 'Parent Category',
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('— None (Top-Level) —'),
                    ),
                    ...parents
                        .where((p) => p.id != widget.existing?.id)
                        .map((p) => DropdownMenuItem(
                              value: p.id,
                              child: Text(p.name),
                            )),
                  ],
                  onChanged: (v) => setState(() => _parentId = v),
                ),
                const SizedBox(height: 16),

                // Image picker
                _buildImagePicker(),
                const SizedBox(height: 16),

                // Toggles row
                Row(
                  children: [
                    Expanded(
                      child: SwitchListTile(
                        title: const Text('Active',
                            style: TextStyle(fontSize: 14)),
                        value: _isActive,
                        onChanged: (v) => setState(() => _isActive = v),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SwitchListTile(
                        title: const Text('Special Collection',
                            style: TextStyle(fontSize: 14)),
                        value: _isSpecial,
                        onChanged: (v) => setState(() => _isSpecial = v),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : Text(isEditing ? 'Save Changes' : 'Create'),
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    final hasImage = _pickedImageBytes != null ||
        (_imageUrl != null && _imageUrl!.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Image',
            style: TextStyle(fontSize: 13, color: AdminTheme.textSecondary)),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: hasImage ? 'Change category image' : 'Upload category image',
          child: InkWell(
            onTap: _pickImage,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                color: AdminTheme.backgroundColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AdminTheme.borderColor),
              ),
              child: hasImage
                  ? Stack(
                      children: [
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _pickedImageBytes != null
                                ? Image.memory(_pickedImageBytes!,
                                    height: 110, fit: BoxFit.contain)
                                : Image.network(_imageUrl!,
                                    height: 110, fit: BoxFit.contain),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: IconButton(
                            icon: const Icon(LucideIcons.x, size: 16),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => setState(() {
                              _pickedImageBytes = null;
                              _pickedImageName = null;
                              _imageUrl = null;
                            }),
                          ),
                        ),
                      ],
                    )
                  : const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.uploadCloud,
                              size: 28, color: AdminTheme.textMuted),
                          SizedBox(height: 6),
                          Text('Click to upload image',
                              style: TextStyle(
                                  fontSize: 12, color: AdminTheme.textMuted)),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _pickedImageBytes = result.files.single.bytes!;
        _pickedImageName = result.files.single.name;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final service = ref.read(categoriesServiceProvider);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    try {
      String? uploadedUrl = _imageUrl;

      // Upload image if picked
      if (_pickedImageBytes != null) {
        final catId = widget.existing?.id ?? 'temp_${DateTime.now().millisecondsSinceEpoch}';
        uploadedUrl = await service.uploadImage(
          catId,
          _pickedImageBytes!,
          _pickedImageName ?? 'image.png',
        );
      }

      if (isEditing) {
        // Update
        final updates = <String, dynamic>{
          'name': _nameCtrl.text.trim(),
          'slug': _slugCtrl.text.trim().isEmpty
              ? _toSlug(_nameCtrl.text.trim())
              : _slugCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'parentId': _parentId,
          'isActive': _isActive,
          'isSpecial': _isSpecial,
          'imageUrl': uploadedUrl,
        };
        await service.update(widget.existing!.id, updates);
        messenger.showSnackBar(
          SnackBar(content: Text('"${_nameCtrl.text.trim()}" updated')),
        );
      } else {
        // Create
        final sortOrder = await service.getNextSortOrder(parentId: _parentId);
        final cat = AdminCategory(
          id: '',
          name: _nameCtrl.text.trim(),
          slug: _slugCtrl.text.trim().isEmpty
              ? _toSlug(_nameCtrl.text.trim())
              : _slugCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          imageUrl: uploadedUrl,
          parentId: _parentId,
          sortOrder: sortOrder,
          isActive: _isActive,
          isSpecial: _isSpecial,
          createdAt: DateTime.now(),
        );
        await service.create(cat);
        messenger.showSnackBar(
          SnackBar(content: Text('"${_nameCtrl.text.trim()}" created')),
        );
      }

      nav.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
