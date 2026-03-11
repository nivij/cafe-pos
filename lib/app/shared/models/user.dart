import '../enums/user_role.dart';

class User {
  final String id;
  final String name;
  final UserRole role;
  final String? branchId;

  User({
    required this.id,
    required this.name,
    required this.role,
    this.branchId,
  });
}