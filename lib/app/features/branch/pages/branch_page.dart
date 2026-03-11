import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../../shared/models/branch.dart';

class BranchPage extends StatelessWidget {
  const BranchPage({super.key});

  @override
  Widget build(BuildContext context) {

    final box = Hive.box<Branch>('branches');

    return Scaffold(
      appBar: AppBar(title: const Text("Branches")),

      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<Branch> box, _) {

          final branches = box.values.toList();

          return ListView.builder(
            itemCount: branches.length,
            itemBuilder: (context, index) {

              final branch = branches[index];

              return ListTile(
                title: Text(branch.name),
                subtitle: Text("${branch.locality}, ${branch.city}"),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    box.deleteAt(index);
                  },
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.addBranch);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}