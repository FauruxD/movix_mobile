import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/movie_model.dart';
import '../providers/app_providers.dart';
import 'movix_image.dart';

class MovieCard extends ConsumerWidget {
  const MovieCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.showFavorite = true,
    this.compact = false,
    this.showYear = true,
  });

  final Movie movie;
  final VoidCallback onTap;
  final bool showFavorite;
  final bool compact;
  final bool showYear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoriteProvider);
    final isFavorite = favoriteIds.contains(movie.id);

    return AspectRatio(
      aspectRatio: 2 / 3,
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(7),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MovixImage(path: movie.displayPoster, fit: BoxFit.cover),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.45, 0.72, 1],
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.58),
                        Colors.black.withValues(alpha: 0.94),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: compact ? 6 : 8,
                left: compact ? 6 : 8,
                child: _RatingBadge(rating: movie.rating, compact: compact),
              ),
              if (showFavorite)
                Positioned(
                  top: compact ? 2 : 4,
                  right: compact ? 2 : 4,
                  child: IconButton(
                    tooltip: isFavorite ? 'Hapus favorit' : 'Simpan favorit',
                    onPressed: () =>
                        ref.read(favoriteProvider.notifier).toggle(movie),
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? AppColors.red : Colors.white,
                      size: compact ? 18 : 20,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.28),
                      minimumSize: Size.square(compact ? 30 : 34),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ),
              Positioned(
                left: compact ? 8 : 10,
                right: compact ? 8 : 10,
                bottom: compact ? 8 : 10,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 12.5 : 14,
                        height: 1.12,
                        fontWeight: FontWeight.w800,
                        shadows: const [
                          Shadow(
                            blurRadius: 8,
                            color: Colors.black,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                    if (showYear) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${movie.year} - ${movie.primaryGenre}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.yellow,
                          fontSize: compact ? 10.5 : 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating, required this.compact});

  final double rating;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.yellow,
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        rating.toStringAsFixed(1),
        style: TextStyle(
          color: AppColors.black,
          fontSize: compact ? 10.5 : 12,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
    );
  }
}
