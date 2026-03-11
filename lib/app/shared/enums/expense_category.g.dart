// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_category.dart';

class ExpenseCategoryAdapter extends TypeAdapter<ExpenseCategory> {
  @override
  final int typeId = 14;

  @override
  ExpenseCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ExpenseCategory.purchase;
      case 1:
        return ExpenseCategory.salary;
      case 2:
        return ExpenseCategory.utility;
      default:
        return ExpenseCategory.utility;
    }
  }

  @override
  void write(BinaryWriter writer, ExpenseCategory obj) {
    switch (obj) {
      case ExpenseCategory.purchase:
        writer.writeByte(0);
        break;
      case ExpenseCategory.salary:
        writer.writeByte(1);
        break;
      case ExpenseCategory.utility:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
