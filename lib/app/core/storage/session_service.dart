import 'package:hive/hive.dart';

import '../../shared/enums/user_role.dart';
import '../../shared/models/user.dart';

/// Persists the logged-in user to a plain Hive box (no adapter needed —
/// we just store primitive values by key).
class SessionService {
  static const _box    = 'session';
  static const _kId    = 'id';
  static const _kName  = 'name';
  static const _kRole  = 'role';
  static const _kBranch = 'branchId';

  static Box get _b => Hive.box(_box);

  /// Call once in main() before runApp.
  static Future<void> init() => Hive.openBox(_box);

  /// Returns the persisted user, or null if no session exists.
  static User? restore() {
    final id   = _b.get(_kId)   as String?;
    final name = _b.get(_kName) as String?;
    final roleIndex = _b.get(_kRole) as int?;

    if (id == null || name == null || roleIndex == null) return null;

    return User(
      id:       id,
      name:     name,
      role:     UserRole.values[roleIndex],
      branchId: _b.get(_kBranch) as String?,
    );
  }

  /// Saves the user to persistent storage.
  static Future<void> save(User user) async {
    await _b.put(_kId,    user.id);
    await _b.put(_kName,  user.name);
    await _b.put(_kRole,  user.role.index);
    await _b.put(_kBranch, user.branchId);
  }

  /// Clears the session.
  static Future<void> clear() => _b.clear();
}
