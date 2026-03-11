import 'package:hive/hive.dart';

part 'expense_category.g.dart';

/// Three clear categories matching the business reality:
/// - purchase : raw material costs (milk, chai powder, sugar, etc.)
/// - salary   : staff wages / advances
/// - utility  : rent, electricity, maintenance, internet, water
@HiveType(typeId: 14)
enum ExpenseCategory {
  @HiveField(0)
  purchase, // raw materials / ingredients

  @HiveField(1)
  salary, // staff salary / advance

  @HiveField(2)
  utility, // rent, electricity, maintenance
}

extension ExpenseCategoryX on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.purchase:
        return 'Purchase';
      case ExpenseCategory.salary:
        return 'Salary';
      case ExpenseCategory.utility:
        return 'Utility';
    }
  }

  String get subtitle {
    switch (this) {
      case ExpenseCategory.purchase:
        return 'Milk, chai powder, ingredients…';
      case ExpenseCategory.salary:
        return 'Staff wages & advances';
      case ExpenseCategory.utility:
        return 'Rent, electricity, maintenance…';
    }
  }
}
