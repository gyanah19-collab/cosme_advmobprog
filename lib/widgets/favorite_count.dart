import 'package:flutter/material.dart';

class FavoriteCount extends StatelessWidget {
  const FavoriteCount({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count == 1 ? 'favorite movie' : 'favorite movies';

    return Text(
      '$count $label',
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}
