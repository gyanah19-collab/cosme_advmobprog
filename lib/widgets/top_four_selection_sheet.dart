import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie.dart';
import '../providers/movie_provider.dart';

class TopFourSelectionSheet extends StatelessWidget {
  const TopFourSelectionSheet({
    super.key,
    required this.slotIndex,
  });

  final int slotIndex;

  static Future<void> show(
    BuildContext context, {
    required int slotIndex,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TopFourSelectionSheet(slotIndex: slotIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovieProvider>();
    final currentMovie = provider.topFourMovies[slotIndex];
    final availableMovies = provider.favoriteMovies.where((movie) {
      return !provider.isInTopFour(movie.id) || movie.id == currentMovie?.id;
    }).toList(growable: false);

    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.78,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose a Favorite Film',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Only movies already added to Favorites can be selected.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white60,
                    ),
              ),
              if (currentMovie != null) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    await provider.removeFromTopFour(slotIndex);
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                  label: const Text('Remove current film from Top 4'),
                ),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: availableMovies.isEmpty
                    ? const Center(
                        child: Text(
                          'Add movies to Favorites first, then return here.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.separated(
                        itemCount: availableMovies.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final movie = availableMovies[index];
                          return _MovieChoiceTile(
                            movie: movie,
                            isSelected: currentMovie?.id == movie.id,
                            onTap: () async {
                              await provider.setTopFourMovie(slotIndex, movie);
                              if (context.mounted) Navigator.pop(context);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MovieChoiceTile extends StatelessWidget {
  const _MovieChoiceTile({
    required this.movie,
    required this.isSelected,
    required this.onTap,
  });

  final Movie movie;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 6),
      onTap: onTap,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.asset(
          movie.posterPath,
          width: 46,
          height: 68,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const SizedBox(
              width: 46,
              height: 68,
              child: ColoredBox(
                color: Color(0xFF283441),
                child: Icon(Icons.broken_image_outlined),
              ),
            );
          },
        ),
      ),
      title: Text(movie.title),
      subtitle: Text('${movie.year}'),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: Color(0xFF00C030))
          : const Icon(Icons.add_circle_outline),
    );
  }
}
