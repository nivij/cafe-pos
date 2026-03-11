import 'package:hive/hive.dart';

part 'branch.g.dart';

@HiveType(typeId: 5)
class Branch extends HiveObject {

  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String locality;

  @HiveField(3)
  String city;

  Branch({
    required this.id,
    required this.name,
    required this.locality,
    required this.city,
  });
}