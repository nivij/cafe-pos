import 'package:hive/hive.dart';

import '../enums/expense_category.dart';

part 'expense.g.dart';

@HiveType(typeId: 2)
class Expense extends HiveObject {

  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  double amount;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  String branchId;

  /// Category added — defaults to utility so old data doesn't break
  @HiveField(5)
  ExpenseCategory category;

  /// Optional: staff id when category is salary
  @HiveField(6)
  String? staffId;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.createdAt,
    required this.branchId,
    this.category = ExpenseCategory.utility,
    this.staffId,
  });
}