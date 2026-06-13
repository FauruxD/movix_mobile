import 'package:flutter/material.dart';

import '../../core/utils/responsive.dart';
import '../../data/models/movie_model.dart';
import 'movie_card.dart';

class MovieGrid extends StatelessWidget {
  const MovieGrid({
    super.key,
    required this.movies,
    required this.onMovieTap,
    this.compact = false,
    this.showFavorite = true,
    this.columns,
  });

  final List<Movie> movies;
  final ValueChanged<Movie> onMovieTap;
  final bool compact;
  final bool showFavorite;
  final int? columns;

  @override
  Widget build(BuildContext context) {
    final count =
        columns ??
        (compact
            ? Responsive.compactGridColumns(context)
            : Responsive.movieGridColumns(context));
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: movies.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: count,
        crossAxisSpacing: compact ? 14 : 16,
        mainAxisSpacing: compact ? 18 : 16,
        childAspectRatio: 2 / 3,
      ),
      itemBuilder: (context, index) {
        final movie = movies[index];
        return MovieCard(
          movie: movie,
          compact: compact,
          showFavorite: showFavorite,
          showYear: !compact,
          onTap: () => onMovieTap(movie),
        );
      },
    );
  }
}
