import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/order_status.dart';
import '../../../shared/models/orders.dart';
import '../../../shared/models/table_model.dart';
import '../../auth/bloc/auth_bloc.dart';

class TableGridPage extends StatelessWidget {
  const TableGridPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: Hive.box<Orders>('orders').listenable(),
          builder: (context, Box<Orders> ordersBox, _) {
            return ValueListenableBuilder(
              valueListenable: Hive.box<TableModel>('tables').listenable(),
              builder: (context, Box<TableModel> tableBox, _) {
                final tables = tableBox.values.where((t) {
                  if (auth.isAdmin) return true;
                  return t.branchId == auth.state?.branchId;
                }).toList();

                final allOrders = ordersBox.values.toList();

                // Build summary counts
                final occupied = tables.where((t) => _isOccupied(t, allOrders)).length;
                final available = tables.length - occupied;

                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // ── APP BAR ──────────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 40, height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.textPrimary),
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Text('Table Map',
                                  style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ── SUMMARY PILLS ────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        child: Row(
                          children: [
                            _SummaryPill(label: 'Available', count: available, color: AppColors.success),
                            const SizedBox(width: 10),
                            _SummaryPill(label: 'Occupied', count: occupied, color: AppColors.danger),
                            const SizedBox(width: 10),
                            _SummaryPill(label: 'Total', count: tables.length, color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    ),

                    // ── TABLE GRID ───────────────────────────────────
                    tables.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 64, height: 64,
                                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
                                    child: const Icon(Icons.table_restaurant_rounded, color: AppColors.textMuted, size: 30),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text('No tables yet', style: TextStyle(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 6),
                                  const Text('Add tables from management', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                                ],
                              ),
                            ),
                          )
                        : SliverPadding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                            sliver: SliverGrid(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final table = tables[index];
                                  final activeOrders = allOrders.where((o) =>
                                      o.tableId == table.id &&
                                      (o.status == OrderStatus.open || o.status == OrderStatus.hold)).toList();
                                  final isOccupied = activeOrders.isNotEmpty;
                                  final activeOrder = isOccupied ? activeOrders.first : null;

                                  return _TableCard(
                                    table: table,
                                    isOccupied: isOccupied,
                                    activeOrder: activeOrder,
                                    onTap: () async {
                                      HapticFeedback.lightImpact();
                                      final msg = await Navigator.pushNamed(
                                        context,
                                        AppRoutes.billing,
                                        arguments: isOccupied ? activeOrder! : table,
                                      );
                                      if (msg != null && context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Row(children: [
                                              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                                              const SizedBox(width: 10),
                                              Text(msg.toString()),
                                            ]),
                                            backgroundColor: const Color(0xFF22C55E),
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            duration: const Duration(seconds: 3),
                                          ),
                                        );
                                      }
                                    },
                                  );
                                },
                                childCount: tables.length,
                              ),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.85,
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

  bool _isOccupied(TableModel table, List<Orders> orders) {
    return orders.any((o) =>
        o.tableId == table.id &&
        (o.status == OrderStatus.open || o.status == OrderStatus.hold));
  }
}

// ── SUMMARY PILL ──────────────────────────────────────────────────────────────

class _SummaryPill extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _SummaryPill({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 7),
          Text('$count $label', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ── TABLE CARD ────────────────────────────────────────────────────────────────

class _TableCard extends StatefulWidget {
  final TableModel table;
  final bool isOccupied;
  final Orders? activeOrder;
  final VoidCallback onTap;

  const _TableCard({
    required this.table,
    required this.isOccupied,
    required this.activeOrder,
    required this.onTap,
  });

  @override
  State<_TableCard> createState() => _TableCardState();
}

class _TableCardState extends State<_TableCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.isOccupied ? AppColors.danger : AppColors.success;
    final bgColor = widget.isOccupied ? AppColors.dangerDim : AppColors.successDim;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(.4), width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Table icon
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.table_restaurant_rounded, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                widget.table.name,
                style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                widget.isOccupied ? 'Occupied' : 'Available',
                style: TextStyle(color: color.withOpacity(.65), fontSize: 10, fontWeight: FontWeight.w500),
              ),
              if (widget.isOccupied && widget.activeOrder != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(.15),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    '₹${widget.activeOrder!.total.toStringAsFixed(0)}',
                    style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
