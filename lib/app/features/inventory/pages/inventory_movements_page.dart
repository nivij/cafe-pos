import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/inventory_item.dart';
import '../../../shared/models/inventory_movement.dart';

class InventoryMovementsPage extends StatelessWidget {
  final InventoryItem item;
  const InventoryMovementsPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text('${item.name} — History')),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<InventoryMovement>('inventory_movements').listenable(),
        builder: (context, Box<InventoryMovement> box, _) {
          final movements = box.values
              .where((m) => m.itemId == item.id)
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          // Running balance (newest first so we show it per row)
          double runningStock = 0;
          final chronological = movements.reversed.toList();
          final Map<String, double> balanceAfter = {};
          for (final m in chronological) {
            if (m.isAddition) {
              runningStock += m.quantity;
            } else {
              runningStock -= m.quantity;
              if (runningStock < 0) runningStock = 0;
            }
            balanceAfter[m.id] = runningStock;
          }

          if (movements.isEmpty) {
            return const Center(
              child: Text('No movements recorded yet.',
                  style: TextStyle(color: AppColors.textSecondary)),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: movements.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (ctx, i) {
              final m = movements[i];
              final bal = balanceAfter[m.id] ?? 0;
              return _MovementRow(movement: m, balanceAfter: bal, unit: item.unit);
            },
          );
        },
      ),
    );
  }
}

class _MovementRow extends StatelessWidget {
  final InventoryMovement movement;
  final double balanceAfter;
  final String unit;
  const _MovementRow(
      {required this.movement,
      required this.balanceAfter,
      required this.unit});

  @override
  Widget build(BuildContext context) {
    final isIn = movement.isAddition;
    final color = _color(movement.type);
    final sign = isIn ? '+' : '-';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
                color: color.withOpacity(.12),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(_icon(movement.type), color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_label(movement.type),
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                if (movement.note != null)
                  Text(movement.note!,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 11)),
                Text(_formatDate(movement.createdAt),
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 11)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$sign${movement.quantity.toStringAsFixed(2)} $unit',
                style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w700),
              ),
              Text(
                'Balance: ${balanceAfter.toStringAsFixed(2)} $unit',
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _color(MovementType t) {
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

  IconData _icon(MovementType t) {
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

  String _label(MovementType t) {
    switch (t) {
      case MovementType.stockIn:
        return 'Stock In';
      case MovementType.used:
        return 'Used in production';
      case MovementType.waste:
        return 'Waste / Spoilage';
      case MovementType.adjustment:
        return 'Manual Adjustment';
    }
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
