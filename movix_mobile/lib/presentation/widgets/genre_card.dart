import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/genre_model.dart';
import 'movix_image.dart';

class GenreCard extends StatelessWidget {
  const GenreCard({super.key, required this.genre, required this.onTap});

  final MovieGenre genre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 2.25,
              child: MovixImage(path: genre.imagePath, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    genre.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    genre.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        '${genre.total} Film',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_forward, color: AppColors.muted),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
