import 'package:hive/hive.dart';

part 'user_role.g.dart';

@HiveType(typeId: 4)
enum UserRole {

  @HiveField(0)
  admin,

  @HiveField(1)
  manager,

  @HiveField(2)
  cashier,

}