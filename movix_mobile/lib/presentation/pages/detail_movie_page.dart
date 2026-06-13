import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/movie_model.dart';
import '../providers/app_providers.dart';
import '../widgets/custom_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/movie_card.dart';
import '../widgets/movix_app_bar.dart';
import '../widgets/movix_image.dart';
import '../widgets/section_title.dart';

class DetailMoviePage extends ConsumerWidget {
  const DetailMoviePage({super.key, required this.movieId});

  final String movieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMovie = ref.watch(movieDetailProvider(movieId));

    return Scaffold(
      appBar: const MovixAppBar(active: 'film'),
      body: asyncMovie.when(
        loading: () => const _DetailLoading(),
        error: (error, stackTrace) =>
            EmptyState(title: 'Gagal membuka film', message: '$error'),
        data: (movie) {
          if (movie == null) {
            return const EmptyState(
              title: 'Film tidak ditemukan',
              message: 'Data film ini tidak tersedia.',
            );
          }
          return _DetailContent(movie: movie);
        },
      ),
    );
  }
}

class _DetailContent extends ConsumerWidget {
  const _DetailContent({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final padding = Responsive.pagePadding(context);
    final related = ref.watch(relatedMoviesProvider(movie));
    final isFavorite = ref.watch(favoriteProvider).contains(movie.id);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Stack(
          children: [
            AspectRatio(
              aspectRatio: Responsive.isTablet(context) ? 3.2 : 1.85,
              child: MovixImage(path: movie.displayBackdrop, fit: BoxFit.cover),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.05),
                      Colors.black,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: padding,
              top: 10,
              child: InkWell(
                onTap: () => context.pop(),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back, size: 18),
                    SizedBox(width: 4),
                    Text(
                      'Kembali',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(padding, 18, padding, 34),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.maxContentWidth(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.yellow,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          movie.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: AppColors.black,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          movie.genre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.yellow,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: isFavorite
                            ? 'Hapus favorit'
                            : 'Simpan favorit',
                        onPressed: () =>
                            ref.read(favoriteProvider.notifier).toggle(movie),
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? AppColors.red : Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.title.toUpperCase(),
                    style: Theme.of(
                      context,
                    ).textTheme.headlineLarge?.copyWith(fontSize: 30),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    movie.description,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFFE6E6E6),
                    ),
                  ),
                  const SizedBox(height: 14),
                  CustomButton(
                    label: 'Watch Now',
                    icon: Icons.play_arrow,
                    onPressed: () => context.push('/player/${movie.id}'),
                  ),
                  const SizedBox(height: 56),
                  const SectionTitle(title: 'Film Lainnya'),
                  const SizedBox(height: 14),
                  related.when(
                    loading: () => const LoadingSkeleton(height: 210),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (items) => SizedBox(
                      height: 168,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return SizedBox(
                            width: 112,
                            child: MovieCard(
                              movie: item,
                              compact: true,
                              showFavorite: false,
                              onTap: () => context.push('/movie/${item.id}'),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailLoading extends StatelessWidget {
  const _DetailLoading();

  @override
  Widget build(BuildContext context) {
    final padding = Responsive.pagePadding(context);
    return ListView(
      padding: EdgeInsets.all(padding),
      children: const [
        LoadingSkeleton(height: 210),
        SizedBox(height: 16),
        LoadingSkeleton(height: 28, width: 220),
        SizedBox(height: 12),
        LoadingSkeleton(height: 80),
      ],
    );
  }
}
