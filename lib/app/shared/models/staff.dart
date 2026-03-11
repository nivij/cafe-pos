import 'package:hive/hive.dart';
import '../enums/user_role.dart';

part 'staff.g.dart';

@HiveType(typeId: 3)
class Staff extends HiveObject {

  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  UserRole role;

  @HiveField(3)
  String branchId;

  Staff({
    required this.id,
    required this.name,
    required this.role,
    required this.branchId,
  });
}