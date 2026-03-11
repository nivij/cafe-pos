import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/order_status.dart';
import '../../../shared/models/orders.dart';
import '../../../shared/models/table_model.dart';
import '../../auth/bloc/auth_bloc.dart';
import 'order_details_page.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> with SingleTickerProviderStateMixin {
  late TabController _tab;
  static const _tabs = ['All', 'Active', 'Paid', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  Future<void> _freeTable(String? tableId) async {
    if (tableId == null) return;
    final tableBox = Hive.box<TableModel>('tables');
    final table = tableBox.get(tableId);
    if (table == null) return;
    final ordersBox = Hive.box<Orders>('orders');
    final stillActive = ordersBox.values.any((o) =>
        o.tableId == tableId &&
        (o.status == OrderStatus.open || o.status == OrderStatus.hold));
    if (!stillActive) { table.status = 'available'; await table.save(); }
  }

  Future<void> _payOrder(Orders order) async {
    HapticFeedback.mediumImpact();
    order.status = OrderStatus.paid;
    await order.save();
    await _freeTable(order.tableId);
  }

  Future<void> _cancelOrder(BuildContext ctx, Orders order) async {
    final confirm = await showModalBottomSheet<bool>(
      context: ctx,
      backgroundColor: Colors.transparent,
      builder: (_) => _CancelSheet(orderRef: order.id.substring(0, 6).toUpperCase()),
    );
    if (confirm != true) return;
    HapticFeedback.heavyImpact();
    order.status = OrderStatus.cancelled;
    await order.save();
    await _freeTable(order.tableId);
  }

  List<Orders> _filtered(List<Orders> all, int tabIndex) {
    switch (tabIndex) {
      case 1: return all.where((o) => o.status == OrderStatus.open || o.status == OrderStatus.hold).toList();
      case 2: return all.where((o) => o.status == OrderStatus.paid).toList();
      case 3: return all.where((o) => o.status == OrderStatus.cancelled).toList();
      default: return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>();
    final box = Hive.box<Orders>('orders');
    final tableBox = Hive.box<TableModel>('tables');

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: box.listenable(),
          builder: (context, Box<Orders> box, _) {
            final all = (auth.isAdmin
                    ? box.values.toList()
                    : box.values.where((o) => o.branchId == auth.state?.branchId).toList())
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── HEADER ───────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                          child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(child: Text('Orders', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: AppColors.accentDim, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.accent.withOpacity(.3))),
                        child: Text('${all.length}', style: const TextStyle(color: AppColors.accent, fontSize: 13, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),

                // ── TABS ─────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: TabBar(
                    controller: _tab,
                    isScrollable: true,
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.black,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    unselectedLabelColor: AppColors.textSecondary,
                    tabAlignment: TabAlignment.start,
                    tabs: _tabs.map((t) => Tab(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(t),
                      ),
                    )).toList(),
                  ),
                ),

                const SizedBox(height: 4),

                // ── LIST ─────────────────────────────────────────────
                Expanded(
                  child: TabBarView(
                    controller: _tab,
                    physics: const BouncingScrollPhysics(),
                    children: List.generate(_tabs.length, (i) {
                      final filtered = _filtered(all, i);
                      if (filtered.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 56, height: 56,
                                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                                child: const Icon(Icons.receipt_long_rounded, color: AppColors.textMuted, size: 26),
                              ),
                              const SizedBox(height: 12),
                              const Text('No orders here', style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                            ],
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                        physics: const BouncingScrollPhysics(),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (ctx, index) {
                          final order = filtered[index];
                          final tableName = order.tableId != null
                              ? tableBox.get(order.tableId)?.name ?? 'Unknown'
                              : 'Walk-in';
                          return _OrderCard(
                            order: order,
                            tableName: tableName,
                            onPay: () => _payOrder(order),
                            onCancel: () => _cancelOrder(ctx, order),
                            onView: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => OrderDetailsPage(order: order))),
                          );
                        },
                      );
                    }),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── ORDER CARD ────────────────────────────────────────────────────────────────

class _OrderCard extends StatefulWidget {
  final Orders order;
  final String tableName;
  final VoidCallback onPay, onCancel, onView;
  const _OrderCard({required this.order, required this.tableName, required this.onPay, required this.onCancel, required this.onView});
  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final isActive = o.status == OrderStatus.open || o.status == OrderStatus.hold;
    final statusColor = _statusColor(o.status);

    return GestureDetector(
      onTap: widget.onView,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isActive ? statusColor.withOpacity(.25) : AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Status dot
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Text(
                  'Order #${o.id.substring(0, 6).toUpperCase()}',
                  style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(o.status.name.toUpperCase(),
                      style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                _InfoChip(icon: Icons.table_restaurant_rounded, label: widget.tableName),
                const SizedBox(width: 8),
                _InfoChip(icon: Icons.receipt_rounded, label: '${o.items.length} items'),
                const SizedBox(width: 8),
                _InfoChip(icon: Icons.access_time_rounded, label: _timeAgo(o.createdAt)),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₹${o.total.toStringAsFixed(2)}',
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                ),
                if (isActive)
                  Row(children: [
                    _SmallButton(label: 'Cancel', color: AppColors.danger, onTap: widget.onCancel),
                    const SizedBox(width: 8),
                    _SmallButton(label: 'Mark Paid', color: AppColors.success, filled: true, onTap: widget.onPay),
                  ])
                else
                  _SmallButton(label: 'View', color: AppColors.textSecondary, onTap: widget.onView),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.open: return AppColors.info;
      case OrderStatus.hold: return AppColors.warning;
      case OrderStatus.paid: return AppColors.success;
      case OrderStatus.cancelled: return AppColors.danger;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.day}/${dt.month}';
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}

class _SmallButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool filled;
  final VoidCallback onTap;
  const _SmallButton({required this.label, required this.color, this.filled = false, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: filled ? color : color.withOpacity(.1),
          borderRadius: BorderRadius.circular(9),
          border: filled ? null : Border.all(color: color.withOpacity(.3)),
        ),
        child: Text(label, style: TextStyle(color: filled ? Colors.white : color, fontSize: 12, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

// ── CANCEL SHEET ──────────────────────────────────────────────────────────────

class _CancelSheet extends StatelessWidget {
  final String orderRef;
  const _CancelSheet({required this.orderRef});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(color: AppColors.dangerDim, shape: BoxShape.circle, border: Border.all(color: AppColors.danger.withOpacity(.3))),
            child: const Icon(Icons.close_rounded, color: AppColors.danger, size: 28),
          ),
          const SizedBox(height: 16),
          Text('Cancel Order #$orderRef?', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('This will cancel the order and free the table.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.pop(context, false),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                  alignment: Alignment.center,
                  child: const Text('Keep Order', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.pop(context, true),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(12)),
                  alignment: Alignment.center,
                  child: const Text('Cancel Order', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
