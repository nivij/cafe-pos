import 'package:hive/hive.dart';
import '../../shared/models/table_model.dart';

class TableService {

  static List<TableModel> getTables() {
    final box = Hive.box<TableModel>('tables');
    return box.values.toList();
  }

  static Future<void> addTable(TableModel table) async {
    final box = Hive.box<TableModel>('tables');
    await box.put(table.id, table);
  }

  static Future<void> updateTable(TableModel table) async {
    await table.save();
  }

}