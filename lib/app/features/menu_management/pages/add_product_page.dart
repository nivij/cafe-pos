import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/models/category.dart';
import '../../../shared/models/menu_item.dart';

class AddProductPage extends StatefulWidget {
  final MenuItem? existing; // pass to edit
  const AddProductPage({super.key, this.existing});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  late TextEditingController _nameCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _taxCtrl;
  String? _categoryId;
  String _categoryName = '';

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _priceCtrl = TextEditingController(
        text: e != null ? e.price.toStringAsFixed(0) : '');
    _taxCtrl = TextEditingController(
        text: e != null ? e.taxPercent.toStringAsFixed(0) : '0');
    _categoryId = e?.categoryId;
    _categoryName = e?.category ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _taxCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _categoryName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fill in name and category')));
      return;
    }
    final price = double.tryParse(_priceCtrl.text);
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a valid price')));
      return;
    }

    final tax = double.tryParse(_taxCtrl.text) ?? 0;
    final box = Hive.box<MenuItem>('menu_items');

    if (widget.existing != null) {
      widget.existing!
        ..name = _nameCtrl.text.trim()
        ..price = price
        ..category = _categoryName
        ..categoryId = _categoryId
        ..taxPercent = tax;
      await widget.existing!.save();
    } else {
      final item = MenuItem(
        id: const Uuid().v4(),
        name: _nameCtrl.text.trim(),
        price: price,
        category: _categoryName,
        categoryId: _categoryId,
        taxPercent: tax,
      );
      await box.put(item.id, item);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = Hive.box<Category>('categories')
        .values
        .where((c) => c.isActive)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
          title: Text(widget.existing == null ? 'Add Product' : 'Edit Product')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Product Name',
              hintText: 'e.g. Masala Chai',
              prefixIcon: Icon(Icons.local_cafe_rounded),
            ),
          ),
          const SizedBox(height: 16),

          // Category picker
          categories.isEmpty
              ? Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border)),
                  child: const Text(
                      'No categories found. Add categories in Menu Management first.',
                      style: TextStyle(
                          color: AppColors.textMuted, fontSize: 13)))
              : DropdownButtonFormField<String>(
                  value: _categoryId,
                  dropdownColor: AppColors.surfaceAlt,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories
                      .map((c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    final cat =
                        categories.firstWhere((c) => c.id == v);
                    setState(() {
                      _categoryId = v;
                      _categoryName = cat.name;
                    });
                  },
                ),

          const SizedBox(height: 16),
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Price',
              prefixText: '₹ ',
              prefixIcon: Icon(Icons.currency_rupee_rounded),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _taxCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Tax %',
              hintText: '0',
              suffixText: '%',
              prefixIcon: Icon(Icons.percent_rounded),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tax is applied on top of the price at checkout.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              child: Text(widget.existing == null ? 'Save Product' : 'Update Product'),
            ),
          ),
        ],
      ),
    );
  }
}
