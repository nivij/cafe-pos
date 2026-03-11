import 'package:hive/hive.dart';

part 'menu_item.g.dart';

@HiveType(typeId: 17)
class MenuItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double price;

  @HiveField(3)
  String category; // display label

  @HiveField(4)
  String? categoryId;

  @HiveField(5)
  double taxPercent;

  @HiveField(6)
  bool isActive;

  MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.categoryId,
    this.taxPercent = 0.0,
    this.isActive = true,
  });

  double get priceWithTax => price * (1 + taxPercent / 100);
}