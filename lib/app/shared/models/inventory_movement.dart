import 'package:hive/hive.dart';

part 'inventory_movement.g.dart';

/// The type of inventory movement.
/// - stock_in  : goods received (from a purchase or manual top-up)
/// - used      : consumed during production (milk used for coffee, etc.)
/// - waste     : spoiled / thrown away
/// - adjustment: manual correction (e.g. after physical stock count)
@HiveType(typeId: 9)
enum MovementType {
  @HiveField(0)
  stockIn,

  @HiveField(1)
  used,

  @HiveField(2)
  waste,

  @HiveField(3)
  adjustment,
}

@HiveType(typeId: 18)
class InventoryMovement extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String itemId; // references InventoryItem.id

  @HiveField(2)
  MovementType type;

  @HiveField(3)
  double quantity; // always positive; type determines direction

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  String branchId;

  @HiveField(6)
  String? note; // optional reason / reference (e.g. purchase id)

  InventoryMovement({
    required this.id,
    required this.itemId,
    required this.type,
    required this.quantity,
    required this.createdAt,
    required this.branchId,
    this.note,
  });

  /// stock_in adds to stock; everything else reduces it.
  bool get isAddition => type == MovementType.stockIn || type == MovementType.adjustment;
}
