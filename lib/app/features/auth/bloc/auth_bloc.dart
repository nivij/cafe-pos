import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/session_service.dart';
import '../../../shared/enums/user_role.dart';
import '../../../shared/models/user.dart';

class AuthBloc extends Cubit<User?> {

  /// Restores persisted session on construction — so the bloc
  /// starts with the last logged-in user instead of null.
  AuthBloc() : super(SessionService.restore());

  /// Login as any user and persist the session.
  void loginAs(User user) {
    SessionService.save(user);
    emit(user);
  }

  /// Admin shortcut (used by AdminLoginPage).
  void loginAsAdmin() => loginAs(User(id: '1', name: 'Admin', role: UserRole.admin));

  void loginManagerKochi()   => loginAs(User(id: '2', name: 'Manager Kochi',   role: UserRole.manager,  branchId: 'kochi'));
  void loginManagerCalicut() => loginAs(User(id: '3', name: 'Manager Calicut', role: UserRole.manager,  branchId: 'calicut'));
  void loginCashierKochi()   => loginAs(User(id: '4', name: 'Cashier Kochi',   role: UserRole.cashier,  branchId: 'kochi'));
  void loginCashierCalicut() => loginAs(User(id: '5', name: 'Cashier Calicut', role: UserRole.cashier,  branchId: 'calicut'));

  /// Logout — clears the persisted session.
  void logout() {
    SessionService.clear();
    emit(null);
  }

  bool get isAdmin   => state?.role == UserRole.admin;
  bool get isManager => state?.role == UserRole.manager;
  bool get isCashier => state?.role == UserRole.cashier;
}
