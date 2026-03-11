import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/enums/user_role.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // DashboardBloc is provided at app level in main.dart.
    // Trigger a fresh load every time this page is opened.
    context.read<DashboardBloc>().add(LoadDashboard());
    return const _DashboardView();
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>();
    final user = auth.state;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good Morning' : hour < 17 ? 'Good Afternoon' : 'Good Evening';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(greeting,
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, letterSpacing: 0.3)),
                              const SizedBox(height: 2),
                              Text(user?.name ?? 'Guest',
                                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                            ],
                          ),
                        ),
                        _RoleBadge(role: user?.role),
                        const SizedBox(width: 8),
                        PopupMenuButton<String>(
                          offset: const Offset(0, 44),
                          child: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(Icons.person_outline_rounded, color: AppColors.textPrimary, size: 20),
                          ),
                          onSelected: (v) {
                            if (v == 'logout') {
                              context.read<AuthBloc>().logout();
                              Navigator.pushReplacementNamed(context, AppRoutes.login);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              enabled: false,
                              child: Text('${user?.name}  ·  ${user?.role.name}',
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                            ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: 'logout',
                              child: Row(children: [
                                Icon(Icons.logout_rounded, size: 16, color: AppColors.danger),
                                SizedBox(width: 8),
                                Text('Logout', style: TextStyle(color: AppColors.danger)),
                              ]),
                            ),
                          ],
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: _HeroBanner(todaySales: state.todaySales),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  sliver: SliverGrid.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.55,
                    children: [
                      _StatTile(label: 'Weekly', value: '₹${state.weeklySales.toStringAsFixed(0)}', icon: Icons.show_chart_rounded, color: AppColors.info),
                      _StatTile(label: 'Monthly', value: '₹${state.monthlySales.toStringAsFixed(0)}', icon: Icons.bar_chart_rounded, color: AppColors.success),
                      _StatTile(label: 'Total Orders', value: state.totalOrders.toString(), icon: Icons.receipt_long_rounded, color: AppColors.accent),
                      _StatTile(label: 'Active Now', value: state.activeOrders.toString(), icon: Icons.bolt_rounded, color: AppColors.danger, pulse: state.activeOrders > 0),
                    ],
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('QUICK ACTIONS',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                        const SizedBox(height: 12),
                        _QuickActions(),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('MANAGEMENT',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                        const SizedBox(height: 12),
                        _ManagementSection(),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final double todaySales;
  const _HeroBanner({required this.todaySales});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1400), Color(0xFF2E1F00), Color(0xFF1A1400)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.accent.withOpacity(.25)),
      ),
      child: Stack(
        children: [
          Positioned(right: -30, top: -30,
            child: Container(width: 140, height: 140,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accent.withOpacity(0.07)))),
          Positioned(right: 20, bottom: -20,
            child: Container(width: 80, height: 80,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accent.withOpacity(0.05)))),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.accent.withOpacity(.3)),
                  ),
                  child: const Text('TODAY', style: TextStyle(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                ),
                const SizedBox(height: 10),
                Text('₹${todaySales.toStringAsFixed(0)}',
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1.5, height: 1)),
                const SizedBox(height: 4),
                const Text("Today's Revenue", style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  final bool pulse;
  const _StatTile({required this.label, required this.value, required this.icon, required this.color, this.pulse = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(9)),
              child: Icon(icon, color: color, size: 17),
            ),
            if (pulse) ...[const SizedBox(width: 6), _PulseDot(color: color)],
          ]),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.5), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  final Color color;
  const _PulseDot({required this.color});
  @override
  State<_PulseDot> createState() => _PulseDotState();
}
class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _anim = Tween(begin: 0.3, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Opacity(opacity: _anim.value,
        child: Container(width: 7, height: 7, decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle))),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final UserRole? role;
  const _RoleBadge({this.role});
  @override
  Widget build(BuildContext context) {
    final label = role?.name.toUpperCase() ?? '';
    final color = role == UserRole.admin ? AppColors.accent : role == UserRole.manager ? AppColors.info : AppColors.success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(7), border: Border.all(color: color.withOpacity(.3))),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.0)),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>();
    final items = <_QuickItem>[];
    if (auth.isManager || auth.isCashier) {
      items.add(_QuickItem(label: 'New Order', icon: Icons.add_circle_rounded, color: AppColors.accent, onTap: () async {
          final msg = await Navigator.pushNamed(context, AppRoutes.billing);
          if (msg != null && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                  const SizedBox(width: 10),
                  Text(msg.toString()),
                ]),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }));
      items.add(_QuickItem(label: 'Tables', icon: Icons.table_restaurant_rounded, color: AppColors.info, onTap: () => Navigator.pushNamed(context, AppRoutes.tableManagement)));
      items.add(_QuickItem(label: 'Orders', icon: Icons.receipt_long_rounded, color: AppColors.success, onTap: () => Navigator.pushNamed(context, AppRoutes.orders)));
    }
    if (auth.isAdmin || auth.isManager)
      items.add(_QuickItem(label: 'Sales', icon: Icons.insights_rounded, color: AppColors.warning, onTap: () => Navigator.pushNamed(context, AppRoutes.salesDashboard)));

    return Row(
      children: items.asMap().entries.map((e) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(right: e.key < items.length - 1 ? 10 : 0),
          child: _QuickActionChip(item: e.value),
        ),
      )).toList(),
    );
  }
}

class _QuickItem {
  final String label; final IconData icon; final Color color; final VoidCallback onTap;
  const _QuickItem({required this.label, required this.icon, required this.color, required this.onTap});
}

class _QuickActionChip extends StatefulWidget {
  final _QuickItem item;
  const _QuickActionChip({super.key, required this.item});
  @override
  State<_QuickActionChip> createState() => _QuickActionChipState();
}
class _QuickActionChipState extends State<_QuickActionChip> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.item.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: _pressed ? widget.item.color.withOpacity(.08) : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _pressed ? widget.item.color.withOpacity(.4) : AppColors.border),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(widget.item.icon, color: widget.item.color, size: 22),
            const SizedBox(height: 5),
            Text(widget.item.label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 11, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}

class _ManagementSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>();
    final tiles = <_MgmtTile>[];
    if (auth.isAdmin || auth.isManager) tiles.add(_MgmtTile(title: 'Staff', subtitle: 'Manage your team', icon: Icons.people_alt_rounded, route: AppRoutes.staff, color: AppColors.info));
    if (auth.isAdmin) tiles.add(_MgmtTile(title: 'Branches', subtitle: 'All locations', icon: Icons.store_mall_directory_rounded, route: AppRoutes.branches, color: AppColors.warning));
    if (auth.isAdmin || auth.isManager) tiles.add(_MgmtTile(title: 'Expenses', subtitle: 'Track spending', icon: Icons.account_balance_wallet_rounded, route: AppRoutes.expenses, color: AppColors.danger));
    if (auth.isManager || auth.isCashier) tiles.add(_MgmtTile(title: 'Add Tables', subtitle: 'Configure tables', icon: Icons.add_box_rounded, route: AppRoutes.tables, color: AppColors.success));
    if (auth.isAdmin || auth.isManager || auth.isCashier) tiles.add(_MgmtTile(title: 'Purchases', subtitle: 'Raw materials & supplies', icon: Icons.shopping_cart_rounded, route: AppRoutes.purchases, color: AppColors.success));
    if (auth.isAdmin || auth.isManager || auth.isCashier) tiles.add(_MgmtTile(title: 'Inventory', subtitle: 'Stock levels & movements', icon: Icons.inventory_2_rounded, route: AppRoutes.inventory, color: AppColors.info));
    if (auth.isCashier || auth.isManager) tiles.add(_MgmtTile(title: 'Shifts', subtitle: 'Start & end your shift', icon: Icons.schedule_rounded, route: AppRoutes.shifts, color: AppColors.warning));
    if (auth.isAdmin || auth.isManager || auth.isCashier) tiles.add(_MgmtTile(title: 'Menu', subtitle: 'Products & categories', icon: Icons.restaurant_menu_rounded, route: AppRoutes.menuManagement, color: AppColors.accent));
    return Column(
      children: tiles.map((t) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _MgmtRow(tile: t),
      )).toList(),
    );
  }
}

class _MgmtTile {
  final String title, subtitle, route; final IconData icon; final Color color;
  const _MgmtTile({required this.title, required this.subtitle, required this.icon, required this.route, required this.color});
}

class _MgmtRow extends StatefulWidget {
  final _MgmtTile tile;
  const _MgmtRow({super.key, required this.tile});
  @override
  State<_MgmtRow> createState() => _MgmtRowState();
}
class _MgmtRowState extends State<_MgmtRow> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); Navigator.pushNamed(context, widget.tile.route); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedOpacity(
        opacity: _pressed ? 0.65 : 1.0,
        duration: const Duration(milliseconds: 80),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
          child: Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: widget.tile.color.withOpacity(.12), borderRadius: BorderRadius.circular(11)),
              child: Icon(widget.tile.icon, color: widget.tile.color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.tile.title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
              Text(widget.tile.subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ])),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
          ]),
        ),
      ),
    );
  }
}
