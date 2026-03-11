import 'package:flutter/material.dart';

class ManagementCard extends StatelessWidget {

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const ManagementCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding: EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Icon(icon, size: 32),

            SizedBox(height: 8),

            Text(title,style: TextStyle(color: Colors.black),),
          ],
        ),
      ),
    );
  }
}