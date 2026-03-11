import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../../core/widgets/role_guard.dart';
import '../../../shared/enums/user_role.dart';
import '../../../shared/models/staff.dart';
import '../../auth/bloc/auth_bloc.dart';

class StaffPage extends StatelessWidget {
  const StaffPage({super.key});
  @override
  Widget build(BuildContext context) {

    final auth = context.watch<AuthBloc>();

    final box = Hive.box<Staff>('staff');

    return Scaffold(
      appBar: AppBar(title: const Text("Staff Management")),

      body: ValueListenableBuilder(
        valueListenable: box.listenable(),

        builder: (context, Box<Staff> box, _) {

          List<Staff> staff;

          if (auth.isAdmin) {

            /// Admin sees all staff
            staff = box.values.toList();

          } else {

            /// Manager sees only their branch
            staff = box.values
                .where((s) => s.branchId == auth.state?.branchId)
                .toList();

          }

          return ListView.builder(

            itemCount: staff.length,

            itemBuilder: (context, index) {

              final s = staff[index];

              return ListTile(
                title: Text(s.name),
                subtitle: Text("${s.role.name} • ${s.branchId}"),
              );
            },
          );
        },
      ),
      floatingActionButton: RoleGuard(
        allowed: [
          UserRole.admin,
          UserRole.manager,
        ],
        child: FloatingActionButton(
          onPressed: () {
            Navigator.pushNamed(
              context,
              AppRoutes.addStaff,
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}