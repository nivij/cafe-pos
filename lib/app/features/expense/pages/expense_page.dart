import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/enums/expense_category.dart';
import '../../../shared/models/expense.dart';
import '../../auth/bloc/auth_bloc.dart';

class ExpensePage extends StatefulWidget {
  const ExpensePage({super.key});

  @override
  State<ExpensePage> createState() => _ExpensePageState();
}

class _ExpensePageState extends State<ExpensePage>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  static const _tabs = ['All', 'Purchase', 'Salary', 'Utility'];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Expense>('expenses');

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: box.listenable(),
          builder: (context, Box<Expense> box, _) {
            final auth = context.watch<AuthBloc>();
            final all = (auth.isAdmin
                    ? box.values.toList()
                    : box.values
                        .where((e) => e.branchId == auth.state?.branchId)
                        .toList())
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              size: 16, color: AppColors.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text('Expenses',
                            style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5)),
                      ),
                      GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.addExpense),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.add_rounded,
                              color: Colors.black, size: 22),
                        ),
                      ),
                    ],
                  ),
                ),

                if (all.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: ExpenseCategory.values.map((cat) {
                        final total = all
                            .where((e) => e.category == cat)
                            .fold<double>(0, (s, e) => s + e.amount);
                        if (total == 0) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _SummaryChip(category: cat, total: total),
                        );
                      }).toList(),
                    ),
                  ),
                ],

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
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

                Expanded(
                  child: TabBarView(
                    controller: _tab,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _ExpenseList(expenses: all),
                      _ExpenseList(expenses: all.where((e) => e.category == ExpenseCategory.purchase).toList()),
                      _ExpenseList(expenses: all.where((e) => e.category == ExpenseCategory.salary).toList()),
                      _ExpenseList(expenses: all.where((e) => e.category == ExpenseCategory.utility).toList()),
                    ],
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

class _SummaryChip extends StatelessWidget {
  final ExpenseCategory category;
  final double total;
  const _SummaryChip({required this.category, required this.total});

  @override
  Widget build(BuildContext context) {
    final color = _catColor(category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(.25)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(_catIcon(category), size: 13, color: color),
        const SizedBox(width: 6),
        Text('${category.label}: ₹${total.toStringAsFixed(0)}',
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _ExpenseList extends StatelessWidget {
  final List<Expense> expenses;
  const _ExpenseList({required this.expenses});

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return const Center(
        child: Text('No expenses here',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      physics: const BouncingScrollPhysics(),
      itemCount: expenses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (ctx, i) => _ExpenseCard(expense: expenses[i]),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  final Expense expense;
  const _ExpenseCard({required this.expense});

  @override
  Widget build(BuildContext context) {
    final color = _catColor(expense.category);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
              color: color.withOpacity(.12),
              borderRadius: BorderRadius.circular(11)),
          child: Icon(_catIcon(expense.category), color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(expense.title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: color.withOpacity(.1), borderRadius: BorderRadius.circular(5)),
              child: Text(expense.category.label,
                  style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 6),
            Text('${expense.createdAt.day}/${expense.createdAt.month}/${expense.createdAt.year}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ]),
        ])),
        Text('₹${expense.amount.toStringAsFixed(0)}',
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

Color _catColor(ExpenseCategory c) {
  switch (c) {
    case ExpenseCategory.purchase: return AppColors.success;
    case ExpenseCategory.salary:  return AppColors.info;
    case ExpenseCategory.utility: return AppColors.warning;
  }
}

IconData _catIcon(ExpenseCategory c) {
  switch (c) {
    case ExpenseCategory.purchase: return Icons.shopping_basket_rounded;
    case ExpenseCategory.salary:   return Icons.people_rounded;
    case ExpenseCategory.utility:  return Icons.bolt_rounded;
  }
}
