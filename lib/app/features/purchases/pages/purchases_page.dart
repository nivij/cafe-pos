import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/purchase.dart';
import '../../auth/bloc/auth_bloc.dart';
import 'purchase_detail_page.dart';

class PurchasesPage extends StatelessWidget {
  const PurchasesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: Hive.box<Purchase>('purchases').listenable(),
          builder: (context, Box<Purchase> box, _) {
            final auth = context.watch<AuthBloc>();
            final canAdd = auth.isAdmin || auth.isManager;
            final purchases = (auth.isAdmin
                    ? box.values.toList()
                    : box.values.where((p) => p.branchId == auth.state?.branchId).toList())
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

            // Summary
            final totalSpend = purchases.fold<double>(0, (s, p) => s + p.total);
            final todaySpend = purchases
                .where((p) {
                  final now = DateTime.now();
                  return p.createdAt.day == now.day &&
                      p.createdAt.month == now.month &&
                      p.createdAt.year == now.year;
                })
                .fold<double>(0, (s, p) => s + p.total);

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [

                // ── HEADER ────────────────────────────────────────────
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
                          Text('Purchases', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                          Text('Raw materials & supplies', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ]),
                      ),
                      if (canAdd)
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, AppRoutes.addPurchase),
                          child: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.add_rounded, color: Colors.black, size: 22),
                          ),
                        ),
                    ]),
                  ),
                ),

                // ── SUMMARY CARDS ──────────────────────────────────────
                if (purchases.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(children: [
                        Expanded(child: _StatCard(label: 'Total Spend', value: '₹${totalSpend.toStringAsFixed(0)}', icon: Icons.account_balance_wallet_rounded, color: AppColors.info)),
                        const SizedBox(width: 10),
                        Expanded(child: _StatCard(label: 'Today', value: '₹${todaySpend.toStringAsFixed(0)}', icon: Icons.today_rounded, color: AppColors.warning)),
                        const SizedBox(width: 10),
                        Expanded(child: _StatCard(label: 'Orders', value: '${purchases.length}', icon: Icons.receipt_long_rounded, color: AppColors.success)),
                      ]),
                    ),
                  ),

                // ── SECTION LABEL ──────────────────────────────────────
                if (purchases.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                      child: Text('RECENT PURCHASES', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                    ),
                  ),

                // ── LIST ──────────────────────────────────────────────
                purchases.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Container(
                              width: 64, height: 64,
                              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
                              child: const Icon(Icons.shopping_cart_outlined, color: AppColors.textMuted, size: 30),
                            ),
                            const SizedBox(height: 14),
                            const Text('No purchases yet', style: TextStyle(color: AppColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w600)),
                            if (canAdd) ...[
                              const SizedBox(height: 6),
                              const Text('Tap + to record a purchase', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                            ],
                          ]),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (ctx, i) {
                              final p = purchases[i];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _PurchaseCard(
                                  purchase: p,
                                  onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => PurchaseDetailPage(purchase: p))),
                                ),
                              );
                            },
                            childCount: purchases.length,
                          ),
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

// ── STAT CARD ─────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: color.withOpacity(.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(.2))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(height: 8),
      Text(value, style: TextStyle(color: color, fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
    ]),
  );
}

// ── PURCHASE CARD ─────────────────────────────────────────────────────────────
class _PurchaseCard extends StatelessWidget {
  final Purchase purchase;
  final VoidCallback onTap;
  const _PurchaseCard({required this.purchase, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
        child: Row(children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(color: AppColors.successDim, borderRadius: BorderRadius.circular(13)),
            child: const Icon(Icons.shopping_cart_rounded, color: AppColors.success, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(purchase.supplier, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(5), border: Border.all(color: AppColors.border)),
                child: Text('${purchase.items.length} item${purchase.items.length == 1 ? '' : 's'}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 8),
              Text(_formatDate(purchase.createdAt), style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ]),
          ])),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('₹${purchase.total.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 18),
          ]),
        ]),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    if (dt.day == now.day && dt.month == now.month && dt.year == now.year) {
      return 'Today ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
    }
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
