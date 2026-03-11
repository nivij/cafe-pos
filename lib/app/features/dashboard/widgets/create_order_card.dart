import 'package:flutter/material.dart';

class CreateOrderCard extends StatelessWidget {

  const CreateOrderCard({super.key});

  @override
  Widget build(BuildContext context) {

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, "/billing");
      },

      child: Container(
        height: 80,
        padding: EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(12),
        ),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(
              Icons.add_shopping_cart,
              color: Colors.white,
              size: 30,
            ),

            SizedBox(width: 10),

            Text(
              "Create Order",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}