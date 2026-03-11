import 'package:hive/hive.dart';

part 'category.g.dart';

@HiveType(typeId: 16)
class Category extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  bool isActive;

  Category({
    required this.id,
    required this.name,
    this.isActive = true,
  });
}
