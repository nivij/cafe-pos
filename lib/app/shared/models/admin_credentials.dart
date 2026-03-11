import 'package:hive/hive.dart';

part 'admin_credentials.g.dart';

/// Stores the admin PIN as a SHA-256 hash.
/// Never store the raw PIN — only the hash is persisted.
@HiveType(typeId: 7)
class AdminCredentials extends HiveObject {

  @HiveField(0)
  String pinHash;

  AdminCredentials({required this.pinHash});
}
