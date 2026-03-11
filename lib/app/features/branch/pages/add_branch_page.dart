import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../../shared/models/branch.dart';

class AddBranchPage extends StatefulWidget {
  const AddBranchPage({super.key});

  @override
  State<AddBranchPage> createState() => _AddBranchPageState();
}

class _AddBranchPageState extends State<AddBranchPage> {

  final nameController = TextEditingController();
  final localityController = TextEditingController();
  final cityController = TextEditingController();

  void saveBranch() {

    final branch = Branch(
      id: const Uuid().v4(),
      name: nameController.text,
      locality: localityController.text,
      city: cityController.text,
    );

    Hive.box<Branch>('branches').add(branch);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Add Branch"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Branch Name",
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: localityController,
              decoration: const InputDecoration(
                labelText: "Locality",
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: cityController,
              decoration: const InputDecoration(
                labelText: "City",
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveBranch,
                child: const Text("Save Branch"),
              ),
            )

          ],
        ),
      ),
    );
  }
}