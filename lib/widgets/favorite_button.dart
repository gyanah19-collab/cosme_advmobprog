import 'package:flutter/material.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
  });

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (isFavorite) {
      return FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: const Icon(Icons.favorite, size: 18),
        label: const Text('Favorited'),
      );
    }

    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.favorite_border, size: 18),
      label: const Text('Add'),
    );
  }
}
