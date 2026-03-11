import 'package:flutter/material.dart';

class CategoryBar extends StatelessWidget {

  final List<String> categories;
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const CategoryBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {

    return SizedBox(
      height: 60,

      child: ListView.builder(

        scrollDirection: Axis.horizontal,

        itemCount: categories.length,

        itemBuilder: (context, index) {

          final category = categories[index];

          final isSelected = category == selectedCategory;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),

            child: ElevatedButton(

              style: ElevatedButton.styleFrom(
                backgroundColor:
                isSelected ? Colors.green : Colors.grey[800],
              ),

              onPressed: () {
                onCategorySelected(category);
              },

              child: Text(category),
            ),
          );
        },
      ),
    );
  }
}