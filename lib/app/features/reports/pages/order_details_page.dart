import 'package:flutter/material.dart';

import '../../../shared/models/orders.dart';

class OrderDetailsPage extends StatelessWidget {
  final Orders order;

  const OrderDetailsPage({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order #\${order.id.substring(0, 6).toUpperCase()}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Meta row ──────────────────────────────────────
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                '\${order.createdAt.day}/\${order.createdAt.month}/\${order.createdAt.year}  '
                '\${order.createdAt.hour.toString().padLeft(2, "0")}:\${order.createdAt.minute.toString().padLeft(2, "0")}',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
          if (order.billedByName != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.person_rounded, size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text('Billed by: \${order.billedByName}',
                    style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ],
          const SizedBox(height: 12),
          const Divider(),

          // ── Items ─────────────────────────────────────────
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: order.items.length,
            itemBuilder: (context, index) {
              final item = order.items[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item.name),
                subtitle: Text('Qty: \${item.quantity}  ×  ₹\${item.price.toStringAsFixed(0)}'),
                trailing: Text(
                  '₹\${(item.price * item.quantity).toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            },
          ),

          const Divider(),

          // ── Total ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text('₹\${order.total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}