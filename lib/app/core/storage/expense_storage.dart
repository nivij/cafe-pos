import 'package:hive/hive.dart';
import '../../shared/models/expense.dart';

class ExpenseStorage {

  static const boxName = "expenses";

  static Future<void> addExpense(Expense expense) async {

    final box = Hive.box<Expense>(boxName);

    await box.add(expense);
  }

  static List<Expense> getExpenses() {

    final box = Hive.box<Expense>(boxName);

    return box.values.toList();
  }
}