import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/enums/expense_category.dart';
import '../../../shared/models/expense.dart';
import '../../../shared/models/staff.dart';
import '../../auth/bloc/auth_bloc.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.utility;
  String? _selectedStaffId;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a title')));
      return;
    }
    final amount = double.tryParse(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }

    final branchId = context.read<AuthBloc>().state?.branchId ?? 'admin';

    final expense = Expense(
      id: const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      amount: amount,
      createdAt: DateTime.now(),
      branchId: branchId,
      category: _category,
      staffId: _selectedStaffId,
    );

    await Hive.box<Expense>('expenses').put(expense.id, expense);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>();
    final staffList = Hive.box<Staff>('staff')
        .values
        .where((s) =>
            auth.isAdmin || s.branchId == auth.state?.branchId)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Add Expense')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── CATEGORY PICKER ──────────────────────────────────
          const Text('Category',
              style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          ...ExpenseCategory.values.map((cat) {
            final selected = cat == _category;
            final color = _catColor(cat);
            return GestureDetector(
              onTap: () => setState(() {
                _category = cat;
                if (cat != ExpenseCategory.salary) _selectedStaffId = null;
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected ? color.withOpacity(.1) : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: selected ? color : AppColors.border,
                      width: selected ? 1.5 : 1),
                ),
                child: Row(children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                        color: color.withOpacity(.15),
                        borderRadius: BorderRadius.circular(9)),
                    child: Icon(_catIcon(cat), color: color, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(cat.label,
                        style: TextStyle(
                            color: selected ? color : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                    Text(cat.subtitle,
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 11)),
                  ])),
                  if (selected)
                    Icon(Icons.check_circle_rounded, color: color, size: 20),
                ]),
              ),
            );
          }),

          const SizedBox(height: 16),

          // ── STAFF PICKER for salary ──────────────────────────
          if (_category == ExpenseCategory.salary) ...[
            DropdownButtonFormField<String>(
              value: _selectedStaffId,
              dropdownColor: AppColors.surfaceAlt,
              decoration: const InputDecoration(
                labelText: 'Staff Member (optional)',
                prefixIcon: Icon(Icons.person_outline),
              ),
              items: [
                const DropdownMenuItem(
                    value: null, child: Text('General / Multiple')),
                ...staffList.map((s) => DropdownMenuItem(
                    value: s.id, child: Text('${s.name} (${s.role.name})'))),
              ],
              onChanged: (v) => setState(() => _selectedStaffId = v),
            ),
            const SizedBox(height: 16),
          ],

          TextField(
            controller: _titleCtrl,
            decoration: InputDecoration(
              labelText: _category == ExpenseCategory.purchase
                  ? 'Item (e.g. Full Cream Milk)'
                  : _category == ExpenseCategory.salary
                      ? 'Description (e.g. March Salary)'
                      : 'Description (e.g. Electricity Bill)',
              prefixIcon: const Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: '₹ ',
              prefixIcon: Icon(Icons.currency_rupee_rounded),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              child: const Text('Save Expense'),
            ),
          ),
        ],
      ),
    );
  }
}

Color _catColor(ExpenseCategory c) {
  switch (c) {
    case ExpenseCategory.purchase: return AppColors.success;
    case ExpenseCategory.salary:   return AppColors.info;
    case ExpenseCategory.utility:  return AppColors.warning;
  }
}

IconData _catIcon(ExpenseCategory c) {
  switch (c) {
    case ExpenseCategory.purchase: return Icons.shopping_basket_rounded;
    case ExpenseCategory.salary:   return Icons.people_rounded;
    case ExpenseCategory.utility:  return Icons.bolt_rounded;
  }
}
