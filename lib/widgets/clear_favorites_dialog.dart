import 'package:flutter/material.dart';

class ClearFavoritesDialog extends StatelessWidget {
  const ClearFavoritesDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const ClearFavoritesDialog(),
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Clear Favorites?'),
      content: const Text(
        'This will remove all favorite movies and clear your Top 4 films.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Clear'),
        ),
      ],
    );
  }
}
