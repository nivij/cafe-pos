import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../shared/models/menu_item.dart';

class MenuItemCard extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onTap;

  const MenuItemCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Column(
          children: [
            // Expanded(child: Image.network(item.image)),
            Text(item.name),
            Text("\$${item.price}")
          ],
        ),
      ),
    );
  }
}