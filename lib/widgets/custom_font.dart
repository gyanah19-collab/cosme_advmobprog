import 'package:flutter/material.dart';

class CustomFont extends StatelessWidget {
  final String text;
  final double size;
  final FontWeight weight;
  final Color? color;

  const CustomFont(this.text, {super.key, this.size = 16, this.weight = FontWeight.normal, this.color});

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(fontSize: size, fontWeight: weight, color: color),
      );
}
