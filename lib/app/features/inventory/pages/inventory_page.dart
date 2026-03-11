import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/inventory_item.dart';
import '../../../shared/models/inventory_movement.dart';
import '../../auth/bloc/auth_bloc.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  double _stock(String itemId, List<InventoryMovement> movements) {
    double s = 0;
    for (final m in movements.where((m) => m.itemId == itemId)) {
      m.isAddition ? s += m.quantity : s -= m.quantity;
    }
    return s < 0 ? 0 : s;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: Hive.box<InventoryItem>('inventory_items').listenable(),
          builder: (context, Box<InventoryItem> itemBox, _) {
            return ValueListenableBuilder(
              valueListenable: Hive.box<InventoryMovement>('inventory_movements').listenable(),
              builder: (context, Box<InventoryMovement> movBox, _) {
                final auth = context.watch<AuthBloc>();
                final canManage = auth.isAdmin || auth.isManager;
                final items = (auth.isAdmin
                    ? itemBox.values.toList()
                    : itemBox.values.where((i) => i.branchId == auth.state?.branchId).toList());
                final movements = movBox.values.toList();

                // Summary stats
                final lowCount = items.where((i) => _stock(i.id, movements) <= i.lowStockThreshold).length;

                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [

                    // ── HEADER ──────────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: Row(children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                              child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.textPrimary),
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('Inventory', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                              Text('Stock levels & movements', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ]),
                          ),
                          if (canManage)
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(context, AppRoutes.addInventoryItem),
                              child: Container(
                                width: 40, height: 40,
                                decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(12)),
                                child: const Icon(Icons.add_rounded, color: Colors.black, size: 22),
                              ),
                            ),
                        ]),
                      ),
                    ),

                    // ── SUMMARY PILLS ────────────────────────────────
                    if (items.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                          child: Row(children: [
                            _Pill(label: '${items.length} Items', color: AppColors.info),
                            const SizedBox(width: 8),
                            if (lowCount > 0)
                              _Pill(label: '$lowCount Low Stock', color: AppColors.danger, icon: Icons.warning_rounded),
                          ]),
                        ),
                      ),

                    // ── LIST ─────────────────────────────────────────
                    items.isEmpty
                        ? SliverFillRemaining(
                            child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                              Container(width: 64, height: 64, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)), child: const Icon(Icons.inventory_2_rounded, color: AppColors.textMuted, size: 30)),
                              const SizedBox(height: 14),
                              const Text('No inventory items', style: TextStyle(color: AppColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w600)),
                              if (canManage) ...[
                                const SizedBox(height: 6),
                                const Text('Tap + to add your first item', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                              ],
                            ])),
                          )
                        : SliverPadding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (ctx, i) {
                                  final item = items.toList()[i];
                                  final stock = _stock(item.id, movements);
                                  final isLow = stock <= item.lowStockThreshold;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: _InventoryCard(
                                      item: item,
                                      stock: stock,
                                      isLow: isLow,
                                      canManage: canManage,
                                      onRecord: () => Navigator.pushNamed(context, AppRoutes.addInventoryMovement, arguments: item),
                                      onHistory: () => Navigator.pushNamed(context, AppRoutes.inventoryMovements, arguments: item),
                                    ),
                                  );
                                },
                                childCount: items.length,
                              ),
                            ),
                          ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// ── SUMMARY PILL ──────────────────────────────────────────────────────────────
class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const _Pill({required this.label, required this.color, this.icon});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(color: color.withOpacity(.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(.25))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 12, color: color), const SizedBox(width: 5)],
      Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    ]),
  );
}

// ── INVENTORY CARD ────────────────────────────────────────────────────────────
class _InventoryCard extends StatelessWidget {
  final InventoryItem item;
  final double stock;
  final bool isLow;
  final bool canManage;
  final VoidCallback onRecord;
  final VoidCallback onHistory;
  const _InventoryCard({required this.item, required this.stock, required this.isLow, required this.canManage, required this.onRecord, required this.onHistory});

  @override
  Widget build(BuildContext context) {
    final pct = (item.lowStockThreshold > 0) ? (stock / (item.lowStockThreshold * 5)).clamp(0.0, 1.0) : 1.0;
    final barColor = isLow ? AppColors.danger : stock < item.lowStockThreshold * 2 ? AppColors.warning : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isLow ? AppColors.danger.withOpacity(.3) : AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(color: barColor.withOpacity(.12), borderRadius: BorderRadius.circular(11)),
            child: Icon(Icons.inventory_2_rounded, color: barColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
            Row(children: [
              Text('${stock.toStringAsFixed(2)} ${item.unit}', style: TextStyle(color: barColor, fontSize: 13, fontWeight: FontWeight.w600)),
              if (isLow) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.dangerDim, borderRadius: BorderRadius.circular(5), border: Border.all(color: AppColors.danger.withOpacity(.3))),
                  child: const Text('LOW', style: TextStyle(color: AppColors.danger, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                ),
              ],
            ]),
          ])),
          if (isLow)
            const Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 18),
        ]),

        // ── STOCK BAR ──────────────────────────────────────
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: AppColors.surfaceAlt,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
            minHeight: 5,
          ),
        ),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Threshold: ${item.lowStockThreshold.toStringAsFixed(1)} ${item.unit}', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
          Text('${(pct * 100).toStringAsFixed(0)}% full', style: TextStyle(color: AppColors.textMuted.withOpacity(.7), fontSize: 10)),
        ]),

        // ── ACTIONS ────────────────────────────────────────
        const SizedBox(height: 12),
        Row(children: [
          _Chip(label: 'Record Movement', icon: Icons.swap_vert_rounded, color: AppColors.accent, onTap: () { HapticFeedback.selectionClick(); onRecord(); }),
          const SizedBox(width: 8),
          _Chip(label: 'History', icon: Icons.history_rounded, color: AppColors.info, onTap: onHistory),
        ]),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.icon, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: color.withOpacity(.1), borderRadius: BorderRadius.circular(9), border: Border.all(color: color.withOpacity(.25))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}
