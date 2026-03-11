import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../../shared/enums/user_role.dart';
import '../../../shared/models/branch.dart';
import '../../../shared/models/staff.dart';
import '../../auth/bloc/auth_bloc.dart';

class AddStaffPage extends StatefulWidget {
  const AddStaffPage({super.key});

  @override
  State<AddStaffPage> createState() => _AddStaffPageState();
}

class _AddStaffPageState extends State<AddStaffPage> {

  final nameController = TextEditingController();

  UserRole selectedRole = UserRole.cashier;

  String? selectedBranchId;

  @override
  void initState() {
    super.initState();

    final auth = context.read<AuthBloc>();

    /// If manager → automatically assign branch
    if (auth.isManager) {
      selectedBranchId = auth.state?.branchId;
    }
  }

  void saveStaff() {

    if (nameController.text.isEmpty || selectedBranchId == null) {
      return;
    }

    final staff = Staff(
      id: const Uuid().v4(),
      name: nameController.text,
      role: selectedRole,
      branchId: selectedBranchId!,
    );

    Hive.box<Staff>('staff').add(staff);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    final auth = context.watch<AuthBloc>();

    final branchBox = Hive.box<Branch>('branches');

    final branches = branchBox.values.toList();

    /// Ensure dropdown has a valid initial value
    if (selectedBranchId == null && branches.isNotEmpty) {
      selectedBranchId = branches.first.id;
    }

    /// Role restrictions
    final roles = auth.isAdmin
        ? [UserRole.manager, UserRole.cashier]
        : [UserRole.cashier];

    return Scaffold(

      appBar: AppBar(
        title: const Text("Add Staff"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            /// Staff Name
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Staff Name",
              ),
            ),

            const SizedBox(height: 20),

            /// Role Dropdown
            DropdownButtonFormField<UserRole>(
              value: selectedRole,
              decoration: const InputDecoration(
                labelText: "Role",
              ),

              items: roles.map((role) {

                return DropdownMenuItem(
                  value: role,
                  child: Text(role.name),
                );

              }).toList(),

              onChanged: (role) {
                setState(() {
                  selectedRole = role!;
                });
              },
            ),

            const SizedBox(height: 20),

            /// Branch Dropdown
            DropdownButtonFormField<String>(
              value: selectedBranchId,
              decoration: const InputDecoration(
                labelText: "Branch",
              ),

              items: branches.map((branch) {

                return DropdownMenuItem(
                  value: branch.id,
                  child: Text(
                    "${branch.name} • ${branch.locality}, ${branch.city}",
                  ),
                );

              }).toList(),

              onChanged: auth.isAdmin
                  ? (value) {
                setState(() {
                  selectedBranchId = value!;
                });
              }
                  : null,
            ),

            const SizedBox(height: 30),

            /// Save Button
            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: saveStaff,
                child: const Text("Save Staff"),
              ),
            )

          ],
        ),
      ),
    );
  }
}