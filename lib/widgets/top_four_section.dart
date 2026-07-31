import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../providers/movie_provider.dart';
import 'top_four_slot.dart';

class TopFourSection extends StatelessWidget {
  const TopFourSection({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovieProvider>();
    final movies = provider.topFourMovies;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppConstants.topFourTitle,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
        ),
        const SizedBox(height: 7),
        const Divider(height: 1),
        const SizedBox(height: 16),
        Row(
          children: List.generate(AppConstants.topFourLimit, (index) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == AppConstants.topFourLimit - 1 ? 0 : 8,
                ),
                child: DragTarget<int>(
                  onWillAccept: (sourceIndex) =>
                      sourceIndex != null && sourceIndex != index,
                  onAccept: (sourceIndex) {
                    provider.swapTopFour(sourceIndex, index);
                  },
                  builder: (context, candidateData, rejectedData) {
                    return AnimatedScale(
                      duration: const Duration(milliseconds: 120),
                      scale: candidateData.isNotEmpty ? 1.04 : 1,
                      child: TopFourSlot(
                        index: index,
                        movie: movies[index],
                      ),
                    );
                  },
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        Text(
          'Tap a slot to choose a film. Press and hold a poster to rearrange.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white54,
              ),
        ),
      ],
    );
  }
}
