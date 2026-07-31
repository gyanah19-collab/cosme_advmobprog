import 'package:flutter/material.dart';

import '../models/movie.dart';
import 'top_four_selection_sheet.dart';

class TopFourSlot extends StatelessWidget {
  const TopFourSlot({
    super.key,
    required this.index,
    required this.movie,
  });

  final int index;
  final Movie? movie;

  void _openSelection(BuildContext context) {
    TopFourSelectionSheet.show(context, slotIndex: index);
  }

  @override
  Widget build(BuildContext context) {
    final poster = _PosterSlot(
      movie: movie,
      onTap: () => _openSelection(context),
    );

    if (movie == null) return poster;

    return LongPressDraggable<int>(
      data: index,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 92,
          child: _PosterSlot(movie: movie),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: poster),
      child: poster,
    );
  }
}

class _PosterSlot extends StatelessWidget {
  const _PosterSlot({this.movie, this.onTap});

  final Movie? movie;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: Material(
        color: const Color(0xFF2A3541),
        borderRadius: BorderRadius.circular(4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: movie == null
              ? const Center(
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: Color(0xFF3B5063),
                    child: Icon(Icons.add, color: Colors.white),
                  ),
                )
              : Image.asset(
                  movie!.posterPath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(Icons.broken_image_outlined),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
