import 'package:hive/hive.dart';

import 'order_items.dart';
import 'order_status.dart';

part 'orders.g.dart';
@HiveType(typeId: 0)
class Orders extends HiveObject {

  @HiveField(0)
  String id;

  @HiveField(1)
  double total;

  @HiveField(2)
  DateTime createdAt;

  @HiveField(3)
  List<OrderItem> items;

  @HiveField(4)
  String branchId;

  @HiveField(5)
  OrderStatus status;

  @HiveField(6)
  String? tableId;

  @HiveField(7)
  String? billedByStaffId;

  @HiveField(8)
  String? billedByName;

  Orders({
    required this.id,
    required this.total,
    required this.createdAt,
    required this.items,
    required this.branchId,
    required this.status,
    required this.tableId,
    this.billedByStaffId,
    this.billedByName,
  });
}