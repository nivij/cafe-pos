import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/bloc/auth_bloc.dart';
import '../../shared/enums/user_role.dart';

class RoleGuard extends StatelessWidget {

  final List<UserRole> allowed;
  final Widget child;

  const RoleGuard({
    super.key,
    required this.allowed,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {

    final user = context.watch<AuthBloc>().state;

    if (user == null) return const SizedBox();

    if (!allowed.contains(user.role)) {
      return const SizedBox();
    }

    return child;
  }
}