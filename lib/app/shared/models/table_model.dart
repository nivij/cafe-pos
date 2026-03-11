import 'package:hive/hive.dart';

part 'table_model.g.dart';

@HiveType(typeId: 6)
class TableModel extends HiveObject {

  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String branchId;

  @HiveField(3)
  String status;

  TableModel({
    required this.id,
    required this.name,
    required this.branchId,
    required this.status,
  });
}