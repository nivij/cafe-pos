import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../../core/storage/admin_auth_service.dart';
import '../../../shared/enums/user_role.dart';
import '../../../shared/models/user.dart';
import '../bloc/auth_bloc.dart';
import 'admin_pin_setup_page.dart';

/// Admin login screen with a PIN pad.
/// If no PIN is set up yet, redirects to the setup screen automatically.
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {

  String _pin = '';
  String? _errorMessage;
  bool _isShaking = false;

  static const _pinLength = 4;

  @override
  void initState() {
    super.initState();

    // If no PIN has been configured, go to setup immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!AdminAuthService.hasPinSetup()) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminPinSetupPage()),
        );
      }
    });
  }

  void _onKeyTap(String digit) {
    if (_pin.length >= _pinLength) return;
    setState(() {
      _pin += digit;
      _errorMessage = null;
    });

    if (_pin.length == _pinLength) {
      _verifyPin();
    }
  }

  void _onDelete() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _errorMessage = null;
    });
  }

  void _verifyPin() {
    if (AdminAuthService.verifyPin(_pin)) {
      context.read<AuthBloc>().loginAs(
         User(
          id: 'admin',
          name: 'Admin',
          role: UserRole.admin,
        ),
      );
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } else {
      _shakeAndClear('Incorrect PIN. Try again.');
    }
  }

  void _shakeAndClear(String message) {
    setState(() {
      _isShaking = true;
      _errorMessage = message;
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _pin = '';
          _isShaking = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Login'),
        leading: const BackButton(),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Icon(Icons.admin_panel_settings,
                  size: 56, color: Colors.green),

              const SizedBox(height: 16),

              const Text(
                'Enter Admin PIN',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 32),

              // PIN dots indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                transform: _isShaking
                    ? Matrix4.translationValues(8, 0, 0)
                    : Matrix4.identity(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_pinLength, (i) {
                    final filled = i < _pin.length;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _errorMessage != null
                            ? Colors.red
                            : filled
                                ? Colors.green
                                : Colors.grey.shade700,
                        border: Border.all(
                          color: _errorMessage != null
                              ? Colors.red
                              : Colors.green,
                          width: 2,
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 16),

              // Error message
              AnimatedOpacity(
                opacity: _errorMessage != null ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Text(
                  _errorMessage ?? '',
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),

              const SizedBox(height: 24),

              // PIN pad
              _PinPad(onKeyTap: _onKeyTap, onDelete: _onDelete),

              const SizedBox(height: 24),

              // Change PIN link
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminPinSetupPage(isChanging: true),
                    ),
                  );
                },
                child: const Text(
                  'Change PIN',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable PIN pad widget.
class _PinPad extends StatelessWidget {

  final void Function(String digit) onKeyTap;
  final VoidCallback onDelete;

  const _PinPad({required this.onKeyTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    const keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'del'],
    ];

    return Column(
      children: keys.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((key) {
            if (key.isEmpty) {
              return const SizedBox(width: 80, height: 64);
            }
            if (key == 'del') {
              return _PinKey(
                child: const Icon(Icons.backspace_outlined, size: 22),
                onTap: onDelete,
              );
            }
            return _PinKey(
              child: Text(key,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w500)),
              onTap: () => onKeyTap(key),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}

class _PinKey extends StatelessWidget {

  final Widget child;
  final VoidCallback onTap;

  const _PinKey({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 64,
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF3A3A3A)),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}
