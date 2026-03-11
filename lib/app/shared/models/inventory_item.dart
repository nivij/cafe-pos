import 'package:hive/hive.dart';

part 'inventory_item.g.dart';

@HiveType(typeId: 8)
class InventoryItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String unit; // e.g. kg, litre, pcs

  @HiveField(3)
  String branchId;

  @HiveField(4)
  double lowStockThreshold; // alert when stock falls below this

  InventoryItem({
    required this.id,
    required this.name,
    required this.unit,
    required this.branchId,
    this.lowStockThreshold = 1.0,
  });
}
