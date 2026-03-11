import 'package:flutter/material.dart';
import '../../../shared/models/menu_item.dart';

class MenuGrid extends StatelessWidget {

  final List<MenuItem> items;
  final Function(MenuItem) onItemTap;

  const MenuGrid({
    super.key,
    required this.items,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {

    return GridView.builder(

      padding: const EdgeInsets.all(10),

      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(

        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.2,

      ),

      itemCount: items.length,

      itemBuilder: (context, index) {

        final item = items[index];

        return GestureDetector(

          onTap: () => onItemTap(item),

          child: Card(

            color: Colors.green.shade700,

            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    "₹${item.price}",
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}