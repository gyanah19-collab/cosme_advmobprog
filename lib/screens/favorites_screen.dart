import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/movie_provider.dart';
import '../widgets/empty_favorites_view.dart';
import '../widgets/favorite_movie_card.dart';
import '../widgets/top_four_section.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  Future<void> _confirmClearFavorites(BuildContext context) async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear Favorites?'),
          content: const Text(
            'This will remove all favorite movies and clear your Top 4 films.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Clear All'),
            ),
          ],
        );
      },
    );

    if (shouldClear == true && context.mounted) {
      await context.read<MovieProvider>().clearFavorites();
    }
  }

  @override
  Widget build(BuildContext context) {
    final movieProvider = context.watch<MovieProvider>();
    final favoriteMovies = movieProvider.favoriteMovies;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: TopFourSection(),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${movieProvider.favoriteCount} '
                        '${movieProvider.favoriteCount == 1 ? 'Favorite Movie' : 'Favorite Movies'}',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: favoriteMovies.isEmpty
                          ? null
                          : () => _confirmClearFavorites(context),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Clear All'),
                    ),
                  ],
                ),
              ),
            ),

            if (favoriteMovies.isNotEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Text(
                    'YOUR FAVORITE MOVIES',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),

            if (favoriteMovies.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyFavoritesView(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final movie = favoriteMovies[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: FavoriteMovieCard(movie: movie),
                      );
                    },
                    childCount: favoriteMovies.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}