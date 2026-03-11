import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/inventory_item.dart';
import '../../../shared/models/inventory_movement.dart';
import '../../auth/bloc/auth_bloc.dart';

class AddInventoryMovementPage extends StatefulWidget {
  final InventoryItem item;
  const AddInventoryMovementPage({super.key, required this.item});

  @override
  State<AddInventoryMovementPage> createState() =>
      _AddInventoryMovementPageState();
}

class _AddInventoryMovementPageState extends State<AddInventoryMovementPage> {
  final _qtyCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  MovementType _type = MovementType.stockIn;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final qty = double.tryParse(_qtyCtrl.text);
    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid quantity')),
      );
      return;
    }

    final branchId =
        context.read<AuthBloc>().state?.branchId ?? 'admin';

    final movement = InventoryMovement(
      id: const Uuid().v4(),
      itemId: widget.item.id,
      type: _type,
      quantity: qty,
      createdAt: DateTime.now(),
      branchId: branchId,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );

    await Hive.box<InventoryMovement>('inventory_movements')
        .put(movement.id, movement);

    if (mounted) Navigator.pop(context, 'Movement recorded');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text('Record: ${widget.item.name}')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── TYPE SELECTOR ──────────────────────────────────────
            const Text('Movement Type',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: MovementType.values.map((t) {
                final selected = t == _type;
                return GestureDetector(
                  onTap: () => setState(() => _type = t),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: selected
                          ? _typeColor(t)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: selected
                              ? _typeColor(t)
                              : AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_typeIcon(t),
                            size: 14,
                            color: selected
                                ? Colors.black
                                : AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(_typeLabel(t),
                            style: TextStyle(
                                color: selected
                                    ? Colors.black
                                    : AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Text(
              _typeDescription(_type),
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 24),

            // ── QUANTITY ──────────────────────────────────────────
            TextField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantity',
                suffixText: widget.item.unit,
              ),
            ),
            const SizedBox(height: 16),

            // ── NOTE ──────────────────────────────────────────────
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. morning restock, spoiled batch…',
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Record Movement'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(MovementType t) {
    switch (t) {
      case MovementType.stockIn:
        return AppColors.success;
      case MovementType.used:
        return AppColors.accent;
      case MovementType.waste:
        return AppColors.danger;
      case MovementType.adjustment:
        return AppColors.info;
    }
  }

  IconData _typeIcon(MovementType t) {
    switch (t) {
      case MovementType.stockIn:
        return Icons.add_circle_outline_rounded;
      case MovementType.used:
        return Icons.coffee_rounded;
      case MovementType.waste:
        return Icons.delete_outline_rounded;
      case MovementType.adjustment:
        return Icons.tune_rounded;
    }
  }

  String _typeLabel(MovementType t) {
    switch (t) {
      case MovementType.stockIn:
        return 'Stock In';
      case MovementType.used:
        return 'Used';
      case MovementType.waste:
        return 'Waste';
      case MovementType.adjustment:
        return 'Adjustment';
    }
  }

  String _typeDescription(MovementType t) {
    switch (t) {
      case MovementType.stockIn:
        return 'Goods received — increases current stock.';
      case MovementType.used:
        return 'Consumed in production (e.g. milk used for lattes) — reduces stock.';
      case MovementType.waste:
        return 'Spoiled or thrown away — reduces stock.';
      case MovementType.adjustment:
        return 'Manual correction after a physical stock count — increases stock.';
    }
  }
}
