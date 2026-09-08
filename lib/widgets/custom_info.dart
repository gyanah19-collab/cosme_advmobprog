import 'package:flutter/material.dart';

class CustomInfo extends StatelessWidget {
  final IconData icon;
  final String text;

  const CustomInfo({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(
        children: [Icon(icon, size: 18), const SizedBox(width: 8), Expanded(child: Text(text))],
      );
}
