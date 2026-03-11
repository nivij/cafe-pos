import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/menu_item.dart';
import '../../../shared/models/order_items.dart';
import '../../../shared/models/order_status.dart';
import '../../../shared/models/orders.dart';
import '../../../shared/models/staff.dart';
import '../../../shared/models/table_model.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../menu/data/menu_mock.dart';
import '../model/cart_item.dart';

class BillingPage extends StatefulWidget {
  final TableModel? table;
  final Orders? existingOrder;
  const BillingPage({super.key, this.table, this.existingOrder});
  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> with TickerProviderStateMixin {
  List<CartItem> cart = [];
  String selectedCategory = '';
  TableModel? selectedTable;
  late List<TableModel> tables;
  late List<MenuItem> _menu;
  Orders? _resumingOrder;
  bool get _isResuming => _resumingOrder != null;

  // Biller selection
  Staff? _selectedBiller;
  late List<Staff> _staffList;

  // Cart panel slide animation
  late AnimationController _cartCtrl;
  late Animation<double> _cartAnim;
  bool _cartExpanded = false;

  @override
  void initState() {
    super.initState();
    _cartCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _cartAnim = CurvedAnimation(parent: _cartCtrl, curve: Curves.easeOutCubic);

    final auth = context.read<AuthBloc>();
    final tableBox = Hive.box<TableModel>('tables');

    tables = tableBox.values
        .where((t) => auth.isAdmin || t.branchId == auth.state?.branchId)
        .toList();

    // Build menu: prefer Hive items, fall back to mock
    final hiveItems = Hive.box<MenuItem>('menu_items').values.toList();
    _menu = buildActiveMenu(hiveItems);
    if (_menu.isNotEmpty) selectedCategory = _menu.first.category;

    // Staff list for biller picker — same branch
    _staffList = Hive.box<Staff>('staff')
        .values
        .where((s) => auth.isAdmin || s.branchId == auth.state?.branchId)
        .toList();

    // Pre-select the logged-in user if they are a staff member
    if (auth.state != null) {
      try {
        _selectedBiller = _staffList.firstWhere((s) => s.id == auth.state!.id);
      } catch (_) {
        _selectedBiller = _staffList.isNotEmpty ? _staffList.first : null;
      }
    }

    if (widget.existingOrder != null) {
      _resumingOrder = widget.existingOrder;
      for (final item in _resumingOrder!.items) {
        final menuItem = _menu.firstWhere(
          (m) => m.name == item.name,
          orElse: () => MenuItem(id: item.name, name: item.name, price: item.price, category: 'Other'),
        );
        cart.add(CartItem(item: menuItem, quantity: item.quantity));
      }
      if (_resumingOrder!.tableId != null) {
        selectedTable = tableBox.get(_resumingOrder!.tableId);
      }
    } else {
      selectedTable = widget.table;
    }
  }

  @override
  void dispose() { _cartCtrl.dispose(); super.dispose(); }

  List<OrderItem> _convertCart() =>
      cart.map((c) => OrderItem(name: c.item.name, quantity: c.quantity, price: c.item.price)).toList();

  List<String> get _categories => _menu.map((e) => e.category).toSet().toList();
  List<MenuItem> get _filteredMenu => _menu.where((e) => e.category == selectedCategory).toList();
  double get _total => cart.fold(0, (s, c) => s + c.item.price * c.quantity);
  int get _totalItems => cart.fold(0, (s, c) => s + c.quantity);

  void _addToCart(MenuItem item) {
    HapticFeedback.selectionClick();
    final index = cart.indexWhere((e) => e.item.id == item.id);
    setState(() {
      if (index != -1) cart[index].quantity++;
      else cart.add(CartItem(item: item));
    });
    if (!_cartExpanded && cart.isNotEmpty) {
      setState(() => _cartExpanded = true);
      _cartCtrl.forward();
    }
  }

  void _increase(int i) { HapticFeedback.selectionClick(); setState(() => cart[i].quantity++); }

  void _decrease(int i) {
    HapticFeedback.selectionClick();
    setState(() {
      if (cart[i].quantity > 1) cart[i].quantity--;
      else cart.removeAt(i);
    });
    if (cart.isEmpty) { _cartCtrl.reverse(); setState(() => _cartExpanded = false); }
  }

  Future<void> _saveOrder() async {
    if (cart.isEmpty) return;
    HapticFeedback.mediumImpact();

    final auth = context.read<AuthBloc>();
    final branchId = auth.state?.branchId ?? selectedTable?.branchId ?? 'admin';
    final ordersBox = Hive.box<Orders>('orders');
    final tableBox = Hive.box<TableModel>('tables');

    if (_isResuming) {
      _resumingOrder!.items = _convertCart();
      _resumingOrder!.total = _total;
      if (_selectedBiller != null) {
        _resumingOrder!.billedByStaffId = _selectedBiller!.id;
        _resumingOrder!.billedByName = _selectedBiller!.name;
      }
      await _resumingOrder!.save();
    } else {
      if (selectedTable != null) {
        final hasOpen = ordersBox.values.any(
          (o) => o.tableId == selectedTable!.id && o.status == OrderStatus.open,
        );
        if (hasOpen) {
          _showSnack('Table already has an active order', color: AppColors.warning);
          return;
        }
      }
      final order = Orders(
        id: const Uuid().v4(),
        total: _total,
        createdAt: DateTime.now(),
        items: _convertCart(),
        branchId: branchId,
        tableId: selectedTable?.id,
        status: OrderStatus.open,
        billedByStaffId: _selectedBiller?.id,
        billedByName: _selectedBiller?.name,
      );
      await ordersBox.put(order.id, order);
      if (selectedTable != null) {
        final t = tableBox.get(selectedTable!.id);
        if (t != null) { t.status = 'occupied'; await t.save(); }
      }
    }

    final msg = _isResuming ? 'Order updated!' : 'Order placed!';
    setState(() { cart.clear(); _cartExpanded = false; });
    _cartCtrl.reverse();
    Navigator.pop(context, msg);
  }

  void _showSnack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color ?? AppColors.surface,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── TOP BAR ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_isResuming ? 'Edit Order' : 'New Order',
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                        if (selectedTable != null)
                          Text(selectedTable!.name, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                  // Table selector
                  GestureDetector(
                    onTap: _isResuming ? null : _showTablePicker,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: selectedTable != null ? AppColors.accentDim : AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: selectedTable != null ? AppColors.accent.withOpacity(.4) : AppColors.border),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.table_restaurant_rounded, size: 14,
                            color: selectedTable != null ? AppColors.accent : AppColors.textSecondary),
                        const SizedBox(width: 5),
                        Text(selectedTable?.name ?? 'Table',
                            style: TextStyle(
                              color: selectedTable != null ? AppColors.accent : AppColors.textSecondary,
                              fontSize: 12, fontWeight: FontWeight.w600,
                            )),
                        if (!_isResuming) ...[
                          const SizedBox(width: 4),
                          Icon(Icons.expand_more_rounded, size: 14,
                              color: selectedTable != null ? AppColors.accent : AppColors.textMuted),
                        ],
                      ]),
                    ),
                  ),
                ],
              ),
            ),

            // ── CATEGORY BAR ───────────────────────────────────────
            SizedBox(
              height: 52,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                itemCount: _categories.length,
                itemBuilder: (_, i) {
                  final cat = _categories[i];
                  final selected = cat == selectedCategory;
                  return GestureDetector(
                    onTap: () => setState(() => selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.accent : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: selected ? AppColors.accent : AppColors.border),
                      ),
                      child: Text(cat,
                          style: TextStyle(
                            color: selected ? Colors.black : AppColors.textSecondary,
                            fontSize: 13, fontWeight: FontWeight.w600,
                          )),
                    ),
                  );
                },
              ),
            ),

            // ── MENU GRID ──────────────────────────────────────────
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, crossAxisSpacing: 10,
                  mainAxisSpacing: 10, childAspectRatio: 0.85,
                ),
                itemCount: _filteredMenu.length,
                itemBuilder: (_, i) {
                  final item = _filteredMenu[i];
                  final inCart = cart.any((c) => c.item.id == item.id);
                  final qty = inCart ? cart.firstWhere((c) => c.item.id == item.id).quantity : 0;
                  return _MenuItemCard(item: item, qty: qty, onTap: () => _addToCart(item));
                },
              ),
            ),

            // ── CART PANEL ─────────────────────────────────────────
            _CartPanel(
              cart: cart,
              total: _total,
              totalItems: _totalItems,
              isExpanded: _cartExpanded,
              isResuming: _isResuming,
              animation: _cartAnim,
              staffList: _staffList,
              selectedBiller: _selectedBiller,
              onBillerChanged: (s) => setState(() => _selectedBiller = s),
              onToggle: () {
                setState(() => _cartExpanded = !_cartExpanded);
                if (_cartExpanded) _cartCtrl.forward(); else _cartCtrl.reverse();
              },
              onIncrease: _increase,
              onDecrease: _decrease,
              onPlace: _saveOrder,
            ),
          ],
        ),
      ),
    );
  }

  void _showTablePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _TablePickerSheet(
        tables: tables,
        selected: selectedTable,
        onSelect: (t) {
          setState(() => selectedTable = t);
          Navigator.pop(context);
        },
      ),
    );
  }
}

// ── MENU ITEM CARD ────────────────────────────────────────────────────────────

class _MenuItemCard extends StatefulWidget {
  final MenuItem item;
  final int qty;
  final VoidCallback onTap;
  const _MenuItemCard({required this.item, required this.qty, required this.onTap});
  @override
  State<_MenuItemCard> createState() => _MenuItemCardState();
}

class _MenuItemCardState extends State<_MenuItemCard> with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late AnimationController _bounceCtrl;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
    _bounceAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _bounceCtrl.dispose(); super.dispose(); }

  @override
  void didUpdateWidget(_MenuItemCard old) {
    super.didUpdateWidget(old);
    if (widget.qty > old.qty) _bounceCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final inCart = widget.qty > 0;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: AnimatedBuilder(
          animation: _bounceAnim,
          builder: (_, child) => Transform.scale(scale: _bounceAnim.value, child: child),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: inCart ? AppColors.accentDim : AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: inCart ? AppColors.accent.withOpacity(.5) : AppColors.border, width: inCart ? 1.5 : 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: inCart ? AppColors.accent.withOpacity(.15) : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.local_cafe_rounded,
                          color: inCart ? AppColors.accent : AppColors.textMuted, size: 18),
                    ),
                    if (inCart)
                      Container(
                        width: 22, height: 22,
                        decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                        alignment: Alignment.center,
                        child: Text('${widget.qty}',
                            style: const TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                  ],
                ),
                const Spacer(),
                Text(widget.item.name,
                    style: TextStyle(
                      color: inCart ? AppColors.accent : AppColors.textPrimary,
                      fontSize: 12, fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('₹${widget.item.price.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: inCart ? AppColors.accent.withOpacity(.8) : AppColors.textSecondary,
                      fontSize: 12, fontWeight: FontWeight.w600,
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── CART PANEL ────────────────────────────────────────────────────────────────

class _CartPanel extends StatelessWidget {
  final List<CartItem> cart;
  final double total;
  final int totalItems;
  final bool isExpanded, isResuming;
  final Animation<double> animation;
  final List<Staff> staffList;
  final Staff? selectedBiller;
  final ValueChanged<Staff?> onBillerChanged;
  final VoidCallback onToggle, onPlace;
  final void Function(int) onIncrease, onDecrease;

  const _CartPanel({
    required this.cart,
    required this.total,
    required this.totalItems,
    required this.isExpanded,
    required this.isResuming,
    required this.animation,
    required this.staffList,
    required this.selectedBiller,
    required this.onBillerChanged,
    required this.onToggle,
    required this.onPlace,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.3), blurRadius: 20, offset: const Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── DRAG HANDLE + SUMMARY ROW ──────────────────────
          GestureDetector(
            onTap: totalItems > 0 ? onToggle : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  if (totalItems > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(8)),
                      child: Text('$totalItems', style: const TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Text('Cart', style: TextStyle(
                    color: totalItems > 0 ? AppColors.textPrimary : AppColors.textMuted,
                    fontSize: 15, fontWeight: FontWeight.w700,
                  )),
                  if (totalItems > 0) ...[
                    const SizedBox(width: 6),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.keyboard_arrow_up_rounded, color: AppColors.textSecondary, size: 20),
                    ),
                  ],
                  const Spacer(),
                  if (totalItems > 0)
                    Text('₹${total.toStringAsFixed(2)}',
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                ],
              ),
            ),
          ),

          // ── EXPANDED CONTENT ───────────────────────────────
          SizeTransition(
            sizeFactor: animation,
            child: Column(
              children: [
                const Divider(height: 1, color: AppColors.border),

                // ── BILLER SELECTOR ────────────────────────
                if (staffList.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: _BillerSelector(
                      staffList: staffList,
                      selected: selectedBiller,
                      onChanged: onBillerChanged,
                    ),
                  ),

                // ── CART ITEMS ─────────────────────────────
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: cart.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (_, i) {
                      final item = cart[i];
                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.item.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                                Text('₹${item.item.price.toStringAsFixed(0)} each', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              _QtyBtn(icon: Icons.remove_rounded, onTap: () => onDecrease(i)),
                              SizedBox(
                                width: 28,
                                child: Text('${item.quantity}', textAlign: TextAlign.center,
                                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
                              ),
                              _QtyBtn(icon: Icons.add_rounded, onTap: () => onIncrease(i)),
                              const SizedBox(width: 12),
                              SizedBox(
                                width: 60,
                                child: Text('₹${(item.item.price * item.quantity).toStringAsFixed(0)}',
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // ── PLACE ORDER BUTTON ─────────────────────────────
          if (totalItems > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: onPlace,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(isResuming ? Icons.update_rounded : Icons.check_circle_rounded, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        isResuming ? 'Update Order' : 'Place Order  ·  ₹${total.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── BILLER SELECTOR ───────────────────────────────────────────────────────────

class _BillerSelector extends StatelessWidget {
  final List<Staff> staffList;
  final Staff? selected;
  final ValueChanged<Staff?> onChanged;

  const _BillerSelector({
    required this.staffList,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Staff>(
          value: selected,
          isExpanded: true,
          dropdownColor: AppColors.surfaceAlt,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
          icon: const Icon(Icons.expand_more_rounded, color: AppColors.textMuted, size: 18),
          hint: const Row(children: [
            Icon(Icons.person_outline_rounded, size: 15, color: AppColors.textMuted),
            SizedBox(width: 6),
            Text('Select biller', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          ]),
          selectedItemBuilder: (_) => staffList.map((s) => Row(children: [
            const Icon(Icons.person_rounded, size: 14, color: AppColors.accent),
            const SizedBox(width: 6),
            Text(s.name,
                style: const TextStyle(
                    color: AppColors.accent, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(width: 4),
            Text('(${s.role.name})',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ])).toList(),
          items: staffList.map((s) => DropdownMenuItem(
            value: s,
            child: Row(children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.person_rounded, size: 15, color: AppColors.accent),
              ),
              const SizedBox(width: 10),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                Text(s.role.name, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
              ]),
            ]),
          )).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ── QTY BUTTON ────────────────────────────────────────────────────────────────

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26, height: 26,
        decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(7), border: Border.all(color: AppColors.border)),
        child: Icon(icon, size: 14, color: AppColors.textSecondary),
      ),
    );
  }
}

// ── TABLE PICKER SHEET ────────────────────────────────────────────────────────

class _TablePickerSheet extends StatelessWidget {
  final List<TableModel> tables;
  final TableModel? selected;
  final void Function(TableModel) onSelect;
  const _TablePickerSheet({required this.tables, required this.selected, required this.onSelect});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          const Text('Select Table', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10, runSpacing: 10,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected == null ? AppColors.accent : AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: selected == null ? AppColors.accent : AppColors.border),
                  ),
                  child: Text('Walk-in', style: TextStyle(color: selected == null ? Colors.black : AppColors.textSecondary, fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ),
              ...tables.map((t) {
                final isSel = t.id == selected?.id;
                return GestureDetector(
                  onTap: () => onSelect(t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSel ? AppColors.accent : AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: isSel ? AppColors.accent : AppColors.border),
                    ),
                    child: Text(t.name, style: TextStyle(color: isSel ? Colors.black : AppColors.textSecondary, fontWeight: FontWeight.w600, fontSize: 13)),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
