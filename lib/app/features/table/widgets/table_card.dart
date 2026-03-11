import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../../../shared/models/order_status.dart';
import '../../../shared/models/orders.dart';
import '../../../shared/models/table_model.dart';

/// Displays a single table card.
/// Occupied status is derived live from the orders box —
/// never from the stale table.status string.
class TableCard extends StatelessWidget {

  final TableModel table;
  final VoidCallback onTap;

  const TableCard({
    super.key,
    required this.table,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    final ordersBox = Hive.box<Orders>('orders');
    final isOccupied = ordersBox.values.any(
      (o) =>
          o.tableId == table.id &&
          (o.status == OrderStatus.open || o.status == OrderStatus.hold),
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isOccupied ? Colors.red : Colors.green,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                table.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isOccupied ? 'Occupied' : 'Available',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}