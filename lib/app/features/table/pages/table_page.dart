import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../core/storage/table_service.dart';
import '../../../shared/models/table_model.dart';
import '../../auth/bloc/auth_bloc.dart';

class AddTablePage extends StatefulWidget {
  const AddTablePage({super.key});

  @override
  State<AddTablePage> createState() => _AddTablePageState();
}

class _AddTablePageState extends State<AddTablePage> {

  final controller = TextEditingController();

  // FIX: dispose controller to prevent memory leak
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> saveTable() async {

    if (controller.text.isEmpty) return;
    final auth = context.read<AuthBloc>();

    final table = TableModel(
      id: const Uuid().v4(),
      name: controller.text,
      branchId: auth.state!.branchId!,
      status: "available",
    );

    await TableService.addTable(table);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(title: const Text("Add Table")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(

          children: [

            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: "Table Name",
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: saveTable,
              child: const Text("Save Table"),
            )

          ],
        ),
      ),
    );
  }
}