import 'package:flutter/material.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../../core/storage/admin_auth_service.dart';

/// Used for both first-time PIN setup and changing an existing PIN.
/// Pass isChanging: true when coming from the settings/change-PIN flow.
class AdminPinSetupPage extends StatefulWidget {

  final bool isChanging;

  const AdminPinSetupPage({super.key, this.isChanging = false});

  @override
  State<AdminPinSetupPage> createState() => _AdminPinSetupPageState();
}

class _AdminPinSetupPageState extends State<AdminPinSetupPage> {

  // Steps: verify old PIN (if changing) → enter new → confirm new
  _SetupStep _step = _SetupStep.enterNew;

  String _pin = '';
  String _firstEntry = '';
  String? _errorMessage;

  static const _pinLength = 4;

  @override
  void initState() {
    super.initState();
    if (widget.isChanging) {
      _step = _SetupStep.verifyOld;
    }
  }

  void _onKeyTap(String digit) {
    if (_pin.length >= _pinLength) return;
    setState(() {
      _pin += digit;
      _errorMessage = null;
    });

    if (_pin.length == _pinLength) {
      _handleComplete();
    }
  }

  void _onDelete() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _errorMessage = null;
    });
  }

  void _handleComplete() async {
    switch (_step) {

      case _SetupStep.verifyOld:
        if (AdminAuthService.verifyPin(_pin)) {
          setState(() {
            _step = _SetupStep.enterNew;
            _pin = '';
          });
        } else {
          _clearWithError('Incorrect current PIN.');
        }
        break;

      case _SetupStep.enterNew:
        if (_pin.length < _pinLength) return;
        setState(() {
          _firstEntry = _pin;
          _step = _SetupStep.confirmNew;
          _pin = '';
        });
        break;

      case _SetupStep.confirmNew:
        if (_pin == _firstEntry) {
          await AdminAuthService.setPin(_pin);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Admin PIN saved successfully.'),
                backgroundColor: Colors.green,
              ),
            );
            // After setup, go to login; after change, just pop back
            if (widget.isChanging) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            }
          }
        } else {
          _clearWithError('PINs do not match. Try again.');
          setState(() {
            _firstEntry = '';
            _step = _SetupStep.enterNew;
          });
        }
        break;
    }
  }

  void _clearWithError(String message) {
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        setState(() {
          _pin = '';
          _errorMessage = message;
        });
      }
    });
  }

  String get _title {
    switch (_step) {
      case _SetupStep.verifyOld:
        return 'Enter Current PIN';
      case _SetupStep.enterNew:
        return widget.isChanging ? 'Enter New PIN' : 'Set Admin PIN';
      case _SetupStep.confirmNew:
        return 'Confirm New PIN';
    }
  }

  String get _subtitle {
    switch (_step) {
      case _SetupStep.verifyOld:
        return 'Verify your identity before changing the PIN.';
      case _SetupStep.enterNew:
        return 'Choose a 4-digit PIN for admin access.';
      case _SetupStep.confirmNew:
        return 'Enter the same PIN again to confirm.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isChanging ? 'Change Admin PIN' : 'Admin Setup'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Icon(Icons.lock_outline, size: 52, color: Colors.green),

              const SizedBox(height: 16),

              Text(
                _title,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text(
                _subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),

              const SizedBox(height: 32),

              // PIN dots
              Row(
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
                      color: filled ? Colors.green : Colors.grey.shade700,
                      border: Border.all(color: Colors.green, width: 2),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 12),

              AnimatedOpacity(
                opacity: _errorMessage != null ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Text(
                  _errorMessage ?? '',
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),

              const SizedBox(height: 24),

              _PinPad(onKeyTap: _onKeyTap, onDelete: _onDelete),
            ],
          ),
        ),
      ),
    );
  }
}

enum _SetupStep { verifyOld, enterNew, confirmNew }

// Shared PIN pad (same as admin_login_page)
class _PinPad extends StatelessWidget {
  final void Function(String) onKeyTap;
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
            if (key.isEmpty) return const SizedBox(width: 80, height: 64);
            if (key == 'del') {
              return _PinKey(
                  child: const Icon(Icons.backspace_outlined, size: 22),
                  onTap: onDelete);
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
