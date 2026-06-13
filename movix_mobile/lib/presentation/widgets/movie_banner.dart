import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/movie_model.dart';
import 'custom_button.dart';
import 'movix_image.dart';

class MovieBanner extends StatelessWidget {
  const MovieBanner({
    super.key,
    required this.movie,
    required this.onTap,
    required this.onPlay,
  });

  final Movie movie;
  final VoidCallback onTap;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: AspectRatio(
              aspectRatio: 2.65,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MovixImage(path: movie.displayBackdrop, fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xE6000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          movie.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          movie.primaryGenre,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.yellow,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          movie.primaryGenre,
          style: const TextStyle(
            color: AppColors.yellow,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        CustomButton(
          label: 'Watch Now',
          icon: Icons.play_arrow,
          compact: true,
          onPressed: onPlay,
        ),
      ],
    );
  }
}
