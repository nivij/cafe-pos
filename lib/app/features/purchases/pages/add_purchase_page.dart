import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/inventory_item.dart';
import '../../../shared/models/inventory_movement.dart';
import '../../../shared/models/purchase.dart';
import '../../auth/bloc/auth_bloc.dart';

class AddPurchasePage extends StatefulWidget {
  const AddPurchasePage({super.key});

  @override
  State<AddPurchasePage> createState() => _AddPurchasePageState();
}

class _AddPurchasePageState extends State<AddPurchasePage> {
  final _supplierCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final List<_PurchaseLineItem> _lines = [];

  @override
  void dispose() {
    _supplierCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _addLine() {
    final branchId = context.read<AuthBloc>().state?.branchId ?? 'admin';
    final items = Hive.box<InventoryItem>('inventory_items')
        .values
        .where((i) => i.branchId == branchId || context.read<AuthBloc>().isAdmin)
        .toList();

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add inventory items first before creating a purchase.'),
        ),
      );
      return;
    }

    setState(() {
      _lines.add(_PurchaseLineItem(
        selectedItem: items.first,
        availableItems: items,
      ));
    });
  }

  double get _total =>
      _lines.fold(0, (s, l) => s + l.quantity * l.unitPrice);

  Future<void> _save() async {
    if (_supplierCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter supplier name')));
      return;
    }
    if (_lines.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Add at least one item')));
      return;
    }

    final branchId = context.read<AuthBloc>().state?.branchId ?? 'admin';
    final now = DateTime.now();
    final purchaseId = const Uuid().v4();

    final purchaseItems = _lines
        .map((l) => PurchaseItem(
              inventoryItemId: l.selectedItem.id,
              itemName: l.selectedItem.name,
              quantity: l.quantity,
              unit: l.selectedItem.unit,
              unitPrice: l.unitPrice,
            ))
        .toList();

    final purchase = Purchase(
      id: purchaseId,
      supplier: _supplierCtrl.text.trim(),
      items: purchaseItems,
      total: _total,
      createdAt: now,
      branchId: branchId,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );

    await Hive.box<Purchase>('purchases').put(purchase.id, purchase);

    // Auto-record a stock_in movement for each purchased item
    final movBox = Hive.box<InventoryMovement>('inventory_movements');
    for (final line in _lines) {
      final movement = InventoryMovement(
        id: const Uuid().v4(),
        itemId: line.selectedItem.id,
        type: MovementType.stockIn,
        quantity: line.quantity,
        createdAt: now,
        branchId: branchId,
        note: 'Purchase from ${_supplierCtrl.text.trim()} (#${purchaseId.substring(0, 6).toUpperCase()})',
      );
      await movBox.put(movement.id, movement);
    }

    if (mounted) Navigator.pop(context, 'Purchase saved & stock updated');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('New Purchase')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _supplierCtrl,
            decoration: const InputDecoration(
              labelText: 'Supplier Name',
              hintText: 'e.g. Daily Dairy Co.',
              prefixIcon: Icon(Icons.storefront_outlined),
            ),
          ),
          const SizedBox(height: 20),

          // ── ITEMS ──────────────────────────────────────────────
          Row(
            children: [
              const Text('Items',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              GestureDetector(
                onTap: _addLine,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accentDim,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.accent.withOpacity(.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded,
                          size: 14, color: AppColors.accent),
                      SizedBox(width: 4),
                      Text('Add Item',
                          style: TextStyle(
                              color: AppColors.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ..._lines.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _LineItemRow(
                  line: e.value,
                  onRemove: () => setState(() => _lines.removeAt(e.key)),
                  onChanged: () => setState(() {}),
                ),
              )),

          if (_lines.isNotEmpty) ...[
            const Divider(color: AppColors.border),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600)),
                Text('₹${_total.toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 16),
          ],

          TextField(
            controller: _noteCtrl,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              child: const Text('Save Purchase & Update Stock'),
            ),
          ),
        ],
      ),
    );
  }
}

// ── LINE ITEM MODEL ───────────────────────────────────────────────────────────

class _PurchaseLineItem {
  InventoryItem selectedItem;
  final List<InventoryItem> availableItems;
  double quantity;
  double unitPrice;

  _PurchaseLineItem({
    required this.selectedItem,
    required this.availableItems,
    this.quantity = 1,
    this.unitPrice = 0,
  });
}

// ── LINE ITEM ROW WIDGET ──────────────────────────────────────────────────────

class _LineItemRow extends StatefulWidget {
  final _PurchaseLineItem line;
  final VoidCallback onRemove;
  final VoidCallback onChanged;
  const _LineItemRow(
      {required this.line, required this.onRemove, required this.onChanged});

  @override
  State<_LineItemRow> createState() => _LineItemRowState();
}

class _LineItemRowState extends State<_LineItemRow> {
  late TextEditingController _qtyCtrl;
  late TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _qtyCtrl = TextEditingController(
        text: widget.line.quantity == 1 ? '' : '${widget.line.quantity}');
    _priceCtrl = TextEditingController(
        text: widget.line.unitPrice == 0 ? '' : '${widget.line.unitPrice}');
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<InventoryItem>(
                  value: widget.line.selectedItem,
                  dropdownColor: AppColors.surfaceAlt,
                  decoration: const InputDecoration(
                    labelText: 'Item',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                  items: widget.line.availableItems
                      .map((i) => DropdownMenuItem(
                            value: i,
                            child: Text(i.name),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => widget.line.selectedItem = v);
                      widget.onChanged();
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: widget.onRemove,
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.dangerDim,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.close_rounded,
                      color: AppColors.danger, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Qty',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    suffixText: widget.line.selectedItem.unit,
                  ),
                  onChanged: (v) {
                    widget.line.quantity = double.tryParse(v) ?? 1;
                    widget.onChanged();
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Unit Price',
                    isDense: true,
                    prefixText: '₹ ',
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                  onChanged: (v) {
                    widget.line.unitPrice = double.tryParse(v) ?? 0;
                    widget.onChanged();
                  },
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 72,
                child: Text(
                  '₹${(widget.line.quantity * widget.line.unitPrice).toStringAsFixed(0)}',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
