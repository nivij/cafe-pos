import 'package:hive/hive.dart';

part 'purchase.g.dart';

@HiveType(typeId: 12)
class PurchaseItem extends HiveObject {
  @HiveField(0)
  String inventoryItemId; // links to InventoryItem

  @HiveField(1)
  String itemName; // denormalised for display without extra lookup

  @HiveField(2)
  double quantity;

  @HiveField(3)
  String unit;

  @HiveField(4)
  double unitPrice;

  PurchaseItem({
    required this.inventoryItemId,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
  });

  double get lineTotal => quantity * unitPrice;
}

@HiveType(typeId: 13)
class Purchase extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String supplier;

  @HiveField(2)
  List<PurchaseItem> items;

  @HiveField(3)
  double total;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  String branchId;

  @HiveField(6)
  String? note;

  Purchase({
    required this.id,
    required this.supplier,
    required this.items,
    required this.total,
    required this.createdAt,
    required this.branchId,
    this.note,
  });
}
