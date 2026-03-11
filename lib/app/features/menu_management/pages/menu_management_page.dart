import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/category.dart';
import '../../../shared/models/menu_item.dart';
import '../../auth/bloc/auth_bloc.dart';
import 'add_product_page.dart';

class MenuManagementPage extends StatefulWidget {
  const MenuManagementPage({super.key});
  @override
  State<MenuManagementPage> createState() => _MenuManagementPageState();
}

class _MenuManagementPageState extends State<MenuManagementPage> with SingleTickerProviderStateMixin {
  late TabController _tab;
  String _productFilter = 'all';
  String _selectedCategoryFilter = 'all';

  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); }
  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>();
    final canManage = auth.isAdmin || auth.isManager;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [

          // ── HEADER ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)), child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.textPrimary)),
              ),
              const SizedBox(width: 14),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Menu', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                Text('Categories & products', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ])),
            ]),
          ),

          // ── TABS ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
              child: TabBar(
                controller: _tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.black,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                unselectedLabelColor: AppColors.textSecondary,
                tabs: const [
                  Tab(text: 'Categories'),
                  Tab(text: 'Products'),
                ],
              ),
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _CategoriesTab(canManage: canManage),
                _ProductsTab(
                  canManage: canManage,
                  filter: _productFilter,
                  categoryFilter: _selectedCategoryFilter,
                  onFilterChanged: (f) => setState(() => _productFilter = f),
                  onCategoryFilterChanged: (f) => setState(() => _selectedCategoryFilter = f),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// CATEGORIES TAB
// ══════════════════════════════════════════════════════════════════════════════

class _CategoriesTab extends StatelessWidget {
  final bool canManage;
  const _CategoriesTab({required this.canManage});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Category>('categories').listenable(),
      builder: (context, Box<Category> box, _) {
        final cats = box.values.toList();
        final activeCount = cats.where((c) => c.isActive).length;

        return Column(children: [

          // ── SUMMARY + ADD ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              if (cats.isNotEmpty) ...[
                _MiniStat(value: '${cats.length}', label: 'Total', color: AppColors.info),
                const SizedBox(width: 8),
                _MiniStat(value: '$activeCount', label: 'Active', color: AppColors.success),
                const SizedBox(width: 8),
                _MiniStat(value: '${cats.length - activeCount}', label: 'Hidden', color: AppColors.textMuted),
                const Spacer(),
              ] else const Spacer(),
              if (canManage)
                GestureDetector(
                  onTap: () => _showAddCategory(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.add_rounded, color: Colors.black, size: 16),
                      SizedBox(width: 4),
                      Text('Add', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 13)),
                    ]),
                  ),
                ),
            ]),
          ),

          // ── LIST ───────────────────────────────────────────
          Expanded(
            child: cats.isEmpty
                ? _EmptyState(icon: Icons.category_rounded, message: 'No categories yet', sub: canManage ? 'Tap Add to create one' : null)
                : ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                    itemCount: cats.length,
                    onReorder: (_, __) {}, // future: persist order
                    itemBuilder: (ctx, i) {
                      final cat = cats[i];
                      return _CategoryCard(key: ValueKey(cat.id), cat: cat, canManage: canManage);
                    },
                  ),
          ),
        ]);
      },
    );
  }

  void _showAddCategory(BuildContext ctx) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: ctx, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16), padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            const Text('New Category', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(labelText: 'Category Name', hintText: 'e.g. Cold Coffee, Snacks')),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (ctrl.text.trim().isEmpty) return;
                  HapticFeedback.mediumImpact();
                  final cat = Category(id: const Uuid().v4(), name: ctrl.text.trim());
                  await Hive.box<Category>('categories').put(cat.id, cat);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Category'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category cat;
  final bool canManage;
  const _CategoryCard({required super.key, required this.cat, required this.canManage});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cat.isActive ? AppColors.border : AppColors.border.withOpacity(.4)),
      ),
      child: Row(children: [
        // Drag handle (visible only to managers)
        if (canManage)
          const Padding(padding: EdgeInsets.only(right: 10), child: Icon(Icons.drag_handle_rounded, color: AppColors.textMuted, size: 18)),

        // Icon
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: cat.isActive ? AppColors.accent.withOpacity(.12) : AppColors.surfaceAlt, borderRadius: BorderRadius.circular(9)),
          child: Icon(Icons.label_rounded, color: cat.isActive ? AppColors.accent : AppColors.textMuted, size: 16),
        ),
        const SizedBox(width: 12),

        // Name
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(cat.name, style: TextStyle(color: cat.isActive ? AppColors.textPrimary : AppColors.textMuted, fontSize: 15, fontWeight: FontWeight.w600)),
          if (!cat.isActive)
            const Text('Hidden from menu', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ])),

        // Toggle
        if (canManage) ...[
          GestureDetector(
            onTap: () async { HapticFeedback.selectionClick(); cat.isActive = !cat.isActive; await cat.save(); },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: cat.isActive ? AppColors.successDim : AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: cat.isActive ? AppColors.success.withOpacity(.3) : AppColors.border),
              ),
              child: Text(cat.isActive ? 'Visible' : 'Hidden', style: TextStyle(color: cat.isActive ? AppColors.success : AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _confirmDelete(context, name: cat.name, onConfirm: () => cat.delete()),
            child: Container(width: 30, height: 30, decoration: BoxDecoration(color: AppColors.dangerDim, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 15)),
          ),
        ] else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: cat.isActive ? AppColors.successDim : AppColors.surfaceAlt, borderRadius: BorderRadius.circular(7)),
            child: Text(cat.isActive ? 'Active' : 'Hidden', style: TextStyle(color: cat.isActive ? AppColors.success : AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
          ),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// PRODUCTS TAB
// ══════════════════════════════════════════════════════════════════════════════

class _ProductsTab extends StatelessWidget {
  final bool canManage;
  final String filter;
  final String categoryFilter;
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<String> onCategoryFilterChanged;
  const _ProductsTab({required this.canManage, required this.filter, required this.categoryFilter, required this.onFilterChanged, required this.onCategoryFilterChanged});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<MenuItem>('menu_items').listenable(),
      builder: (context, Box<MenuItem> itemBox, _) {
        return ValueListenableBuilder(
          valueListenable: Hive.box<Category>('categories').listenable(),
          builder: (context, Box<Category> catBox, _) {
            final allItems = itemBox.values.toList();
            final categories = catBox.values.toList();

            // Filter by status
            var items = filter == 'active'
                ? allItems.where((i) => i.isActive).toList()
                : filter == 'unlisted'
                    ? allItems.where((i) => !i.isActive).toList()
                    : allItems;

            // Filter by category
            if (categoryFilter != 'all') {
              items = items.where((i) => i.category == categoryFilter).toList();
            }

            return Column(children: [

              // ── FILTER ROW ─────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        _Chip(label: 'All', count: allItems.length, selected: filter == 'all', onTap: () => onFilterChanged('all')),
                        const SizedBox(width: 6),
                        _Chip(label: 'Active', count: allItems.where((i) => i.isActive).length, selected: filter == 'active', onTap: () => onFilterChanged('active'), color: AppColors.success),
                        const SizedBox(width: 6),
                        _Chip(label: 'Unlisted', count: allItems.where((i) => !i.isActive).length, selected: filter == 'unlisted', onTap: () => onFilterChanged('unlisted'), color: AppColors.textSecondary),
                      ]),
                    ),
                  ),
                  if (canManage) ...[
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppRoutes.addProduct),
                      child: Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.add_rounded, color: Colors.black, size: 20)),
                    ),
                  ],
                ]),
              ),

              // ── CATEGORY FILTER ────────────────────────────
              if (categories.isNotEmpty)
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    children: [
                      _CatChip(label: 'All', selected: categoryFilter == 'all', onTap: () => onCategoryFilterChanged('all')),
                      ...categories.map((c) => Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: _CatChip(label: c.name, selected: categoryFilter == c.name, onTap: () => onCategoryFilterChanged(c.name)),
                      )),
                    ],
                  ),
                ),

              // ── LIST ──────────────────────────────────────
              Expanded(
                child: items.isEmpty
                    ? _EmptyState(icon: Icons.restaurant_menu_rounded, message: 'No products', sub: canManage ? 'Tap + to add a product' : 'Nothing to show here')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (ctx, i) => _ProductCard(
                          item: items[i],
                          canManage: canManage,
                          onEdit: canManage ? () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => AddProductPage(existing: items[i]))) : null,
                          onToggle: () async { HapticFeedback.selectionClick(); items[i].isActive = !items[i].isActive; await items[i].save(); },
                          onDelete: canManage ? () => _confirmDelete(ctx, name: items[i].name, onConfirm: () => items[i].delete()) : null,
                        ),
                      ),
              ),
            ]);
          },
        );
      },
    );
  }
}

// ── PRODUCT CARD ──────────────────────────────────────────────────────────────
class _ProductCard extends StatelessWidget {
  final MenuItem item;
  final bool canManage;
  final VoidCallback? onEdit, onDelete;
  final VoidCallback onToggle;
  const _ProductCard({required this.item, required this.canManage, this.onEdit, required this.onToggle, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: item.isActive ? AppColors.border : AppColors.border.withOpacity(.35)),
      ),
      child: Row(children: [
        // Icon
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: item.isActive ? AppColors.accent.withOpacity(.1) : AppColors.surfaceAlt, borderRadius: BorderRadius.circular(12)),
          child: Icon(Icons.local_cafe_rounded, color: item.isActive ? AppColors.accent : AppColors.textMuted, size: 20),
        ),
        const SizedBox(width: 12),

        // Info
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(child: Text(item.name, style: TextStyle(color: item.isActive ? AppColors.textPrimary : AppColors.textMuted, fontSize: 14, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
            if (!item.isActive) ...[
              const SizedBox(width: 6),
              Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(5)), child: const Text('unlisted', style: TextStyle(color: AppColors.textMuted, fontSize: 9, fontWeight: FontWeight.w700))),
            ],
          ]),
          const SizedBox(height: 3),
          Row(children: [
            Text('₹${item.price.toStringAsFixed(0)}', style: TextStyle(color: item.isActive ? AppColors.accent : AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w700)),
            if (item.taxPercent > 0) Text(' +${item.taxPercent.toStringAsFixed(0)}%', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            const SizedBox(width: 8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(5)), child: Text(item.category, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w600))),
          ]),
        ])),

        // Actions
        Row(mainAxisSize: MainAxisSize.min, children: [
          if (onEdit != null)
            _ActionBtn(icon: Icons.edit_rounded, color: AppColors.info, dimColor: AppColors.infoDim, onTap: onEdit!),
          const SizedBox(width: 6),
          _ActionBtn(
            icon: item.isActive ? Icons.visibility_rounded : Icons.visibility_off_rounded,
            color: item.isActive ? AppColors.success : AppColors.textMuted,
            dimColor: item.isActive ? AppColors.successDim : AppColors.surfaceAlt,
            onTap: onToggle,
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 6),
            _ActionBtn(icon: Icons.delete_outline_rounded, color: AppColors.danger, dimColor: AppColors.dangerDim, onTap: onDelete!),
          ],
        ]),
      ]),
    );
  }
}

// ── SHARED SMALL WIDGETS ──────────────────────────────────────────────────────

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color, dimColor;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.color, required this.dimColor, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(width: 32, height: 32, decoration: BoxDecoration(color: dimColor, borderRadius: BorderRadius.circular(9), border: Border.all(color: color.withOpacity(.2))), child: Icon(icon, color: color, size: 15)),
  );
}

class _MiniStat extends StatelessWidget {
  final String value, label;
  final Color color;
  const _MiniStat({required this.value, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: color.withOpacity(.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(.2))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13)),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(color: color.withOpacity(.7), fontSize: 11)),
    ]),
  );
}

class _Chip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final Color color;
  const _Chip({required this.label, required this.count, required this.selected, required this.onTap, this.color = AppColors.accent});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: selected ? color.withOpacity(.15) : AppColors.surfaceAlt, borderRadius: BorderRadius.circular(9), border: Border.all(color: selected ? color.withOpacity(.4) : AppColors.border)),
      child: Text('$label ($count)', style: TextStyle(color: selected ? color : AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
    ),
  );
}

class _CatChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CatChip({required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: selected ? AppColors.accentDim : Colors.transparent, borderRadius: BorderRadius.circular(7), border: Border.all(color: selected ? AppColors.accent.withOpacity(.4) : AppColors.border.withOpacity(.5))),
      child: Text(label, style: TextStyle(color: selected ? AppColors.accent : AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? sub;
  const _EmptyState({required this.icon, required this.message, this.sub});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 60, height: 60, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)), child: Icon(icon, color: AppColors.textMuted, size: 28)),
    const SizedBox(height: 12),
    Text(message, style: const TextStyle(color: AppColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w600)),
    if (sub != null) ...[const SizedBox(height: 4), Text(sub!, style: const TextStyle(color: AppColors.textMuted, fontSize: 12))],
  ]));
}

void _confirmDelete(BuildContext ctx, {required String name, required VoidCallback onConfirm}) {
  showModalBottomSheet(
    context: ctx, backgroundColor: Colors.transparent,
    builder: (_) => Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16), padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 20),
        Container(width: 52, height: 52, decoration: BoxDecoration(color: AppColors.dangerDim, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.delete_rounded, color: AppColors.danger, size: 26)),
        const SizedBox(height: 14),
        Text('Delete "$name"?', style: const TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text('This cannot be undone.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.pop(ctx),
              child: Container(padding: const EdgeInsets.symmetric(vertical: 13), decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)), alignment: Alignment.center, child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w700))),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () { Navigator.pop(ctx); onConfirm(); },
              child: Container(padding: const EdgeInsets.symmetric(vertical: 13), decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(12)), alignment: Alignment.center, child: const Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
            ),
          ),
        ]),
      ]),
    ),
  );
}
