import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/inventory_item.dart';
import '../../auth/bloc/auth_bloc.dart';

class AddInventoryItemPage extends StatefulWidget {
  const AddInventoryItemPage({super.key});

  @override
  State<AddInventoryItemPage> createState() => _AddInventoryItemPageState();
}

class _AddInventoryItemPageState extends State<AddInventoryItemPage> {
  final _nameCtrl = TextEditingController();
  final _thresholdCtrl = TextEditingController(text: '1');
  String _selectedUnit = 'kg';

  static const _units = ['kg', 'g', 'litre', 'ml', 'pcs', 'packet', 'box'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _thresholdCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    final branchId = context.read<AuthBloc>().state?.branchId ?? 'admin';
    final threshold = double.tryParse(_thresholdCtrl.text) ?? 1.0;

    final item = InventoryItem(
      id: const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      unit: _selectedUnit,
      branchId: branchId,
      lowStockThreshold: threshold,
    );

    await Hive.box<InventoryItem>('inventory_items').put(item.id, item);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Add Inventory Item')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                hintText: 'e.g. Full Cream Milk',
                prefixIcon: Icon(Icons.inventory_2_outlined),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _selectedUnit,
              decoration: const InputDecoration(labelText: 'Unit'),
              dropdownColor: AppColors.surfaceAlt,
              items: _units
                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedUnit = v!),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _thresholdCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Low Stock Alert Below',
                hintText: '1',
                suffixText: _selectedUnit,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You will see a warning when stock falls below this level.',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Save Item'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
