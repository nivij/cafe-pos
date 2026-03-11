import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../../shared/models/staff.dart';
import '../../../shared/models/user.dart';
import '../bloc/auth_bloc.dart';
import 'admin_login_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final nameController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void login() {

    final box = Hive.box<Staff>('staff');
    Staff? staff;

    try {
      staff = box.values.firstWhere(
        (s) => s.name == nameController.text,
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User not found. Check the name and try again.'),
        ),
      );
      return;
    }

    context.read<AuthBloc>().loginAs(
      User(
        id: staff.id,
        name: staff.name,
        role: staff.role,
        branchId: staff.branchId,
      ),
    );

    Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 300,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Icon(Icons.coffee, size: 52, color: Colors.green),

              const SizedBox(height: 12),

              const Text(
                'Cafe POS',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 32),

              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Staff name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: login,
                  child: const Text('Login'),
                ),
              ),

              const SizedBox(height: 24),

              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('or', style: TextStyle(color: Colors.grey)),
                  ),
                  Expanded(child: Divider()),
                ],
              ),

              const SizedBox(height: 16),

              // Admin login — goes to PIN pad
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  label: const Text('Admin Login'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.green),
                    foregroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminLoginPage(),
                      ),
                    );
                  },
                ),
              ),

              // DEV ONLY: guarded by --dart-define=DEV_MODE=true
              if (const bool.fromEnvironment('DEV_MODE', defaultValue: false)) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () {
                    context.read<AuthBloc>().loginAsAdmin();
                    Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
                  },
                  child: const Text('Dev Login (Admin)'),
                ),
              ],

            ],
          ),
        ),
      ),
    );
  }
}