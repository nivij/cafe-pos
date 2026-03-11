import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../shared/models/expense.dart';
import '../../../shared/models/order_status.dart';
import '../../../shared/models/orders.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../widgets/sales_chart.dart';

class SalesDashboardPage extends StatelessWidget {
  const SalesDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>();

    // Use ValueListenableBuilder on both boxes so the page
    // automatically refreshes when orders or expenses change.
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Dashboard'),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Orders>('orders').listenable(),
        builder: (context, Box<Orders> orderBox, _) {
          return ValueListenableBuilder(
            valueListenable: Hive.box<Expense>('expenses').listenable(),
            builder: (context, Box<Expense> expenseBox, _) {

              final branchId = auth.state?.branchId;

              // Branch filter — admin sees all, others see their branch only
              final List<Orders> allOrders = auth.isAdmin
                  ? orderBox.values.toList()
                  : orderBox.values
                      .where((o) => o.branchId == branchId)
                      .toList();

              final List<Expense> allExpenses = auth.isAdmin
                  ? expenseBox.values.toList()
                  : expenseBox.values
                      .where((e) => e.branchId == branchId)
                      .toList();

              final today = DateTime.now();

              bool isToday(DateTime dt) =>
                  dt.year == today.year &&
                  dt.month == today.month &&
                  dt.day == today.day;

              // Only count paid orders for sales figures
              final paidOrders = allOrders
                  .where((o) => o.status == OrderStatus.paid)
                  .toList();

              final todayOrders =
                  paidOrders.where((o) => isToday(o.createdAt)).toList();

              final todayExpenses =
                  allExpenses.where((e) => isToday(e.createdAt)).toList();

              final totalSales =
                  todayOrders.fold<double>(0, (s, o) => s + o.total);

              final totalExpenses =
                  todayExpenses.fold<double>(0, (s, e) => s + e.amount);

              final net = totalSales - totalExpenses;
              final orderCount = todayOrders.length;
              final average =
                  orderCount == 0 ? 0.0 : totalSales / orderCount;

              // Weekly chart — per-day totals for paid orders this week
              List<double> weeklySalesData() {
                final result = List.filled(7, 0.0);
                for (final order in paidOrders) {
                  final weekday = order.createdAt.weekday - 1;
                  result[weekday] += order.total;
                }
                return result;
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Branch label for non-admin users
                    if (!auth.isAdmin && branchId != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Branch: ${branchId.toUpperCase()}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13),
                        ),
                      ),

                    SalesChart(sales: weeklySalesData()),

                    const SizedBox(height: 20),

                    _infoCard('Today Sales',
                        '₹${totalSales.toStringAsFixed(0)}'),
                    const SizedBox(height: 16),
                    _infoCard('Today Expenses',
                        '₹${totalExpenses.toStringAsFixed(0)}'),
                    const SizedBox(height: 16),
                    _infoCard(
                        'Net Profit', '₹${net.toStringAsFixed(0)}',
                        highlight: net >= 0 ? Colors.green : Colors.red),
                    const SizedBox(height: 16),
                    _infoCard('Orders Today', '$orderCount'),
                    const SizedBox(height: 16),
                    _infoCard('Avg Order Value',
                        '₹${average.toStringAsFixed(0)}'),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _infoCard(String title, String value, {Color? highlight}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: highlight ?? Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}