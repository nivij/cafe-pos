import 'package:hive/hive.dart';

part 'order_items.g.dart';

@HiveType(typeId: 1)
class OrderItem extends HiveObject {

  @HiveField(0)
  String name;

  @HiveField(1)
  int quantity;

  @HiveField(2)
  double price;

  OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
  });
}