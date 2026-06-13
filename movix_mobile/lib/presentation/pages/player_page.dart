import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/video_source_model.dart';
import '../../data/models/movie_model.dart';
import '../providers/app_providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/movie_card.dart';
import '../widgets/movix_app_bar.dart';
import '../widgets/movix_image.dart';
import '../widgets/section_title.dart';
import '../widgets/video_player_widget.dart';

class PlayerPage extends ConsumerWidget {
  const PlayerPage({super.key, required this.movieId});

  final String movieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMovie = ref.watch(movieDetailProvider(movieId));

    return Scaffold(
      body: asyncMovie.when(
        loading: () => const LoadingSkeleton(height: 240),
        error: (error, stackTrace) =>
            EmptyState(title: 'Gagal membuka player', message: '$error'),
        data: (movie) {
          if (movie == null) {
            return const EmptyState(
              title: 'Film tidak ditemukan',
              message: 'Data film ini tidak tersedia.',
            );
          }
          return _PlayerContent(movie: movie);
        },
      ),
    );
  }
}

class _PlayerContent extends ConsumerWidget {
  const _PlayerContent({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = ref.watch(videoSourceProvider(movie));
    final startAt = ref.watch(
      playbackPositionProvider.select(
        (value) => value[movie.id] ?? Duration.zero,
      ),
    );
    final padding = Responsive.pagePadding(context);

    return source.when(
      loading: () => ListView(
        padding: EdgeInsets.zero,
        children: [
          const MovixAppBar(active: 'film'),
          Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: MovixImage(path: movie.displayBackdrop),
              ),
              const CircularProgressIndicator(color: AppColors.yellow),
            ],
          ),
        ],
      ),
      error: (error, stackTrace) =>
          EmptyState(title: 'Video belum tersedia', message: '$error'),
      data: (videoSource) {
        if (videoSource.isArchiveEmbed) {
          return _ArchiveFullscreen(movie: movie, source: videoSource);
        }

        return _DirectPlayerContent(
          movie: movie,
          source: videoSource,
          startAt: startAt,
          padding: padding,
          onPositionChanged: (position) => ref
              .read(playbackPositionProvider.notifier)
              .save(movie.id, position),
        );
      },
    );
  }
}

class _ArchiveFullscreen extends StatelessWidget {
  const _ArchiveFullscreen({required this.movie, required this.source});

  final Movie movie;
  final VideoSource source;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(child: VideoPlayerWidget(source: source)),
          Positioned(
            left: 12,
            top: MediaQuery.paddingOf(context).top + 10,
            child: IconButton.filled(
              tooltip: 'Kembali',
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withValues(alpha: 0.55),
              ),
            ),
          ),
          Positioned(
            left: 62,
            right: 16,
            top: MediaQuery.paddingOf(context).top + 18,
            child: Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                shadows: [Shadow(blurRadius: 8, color: Colors.black)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectPlayerContent extends ConsumerWidget {
  const _DirectPlayerContent({
    required this.movie,
    required this.source,
    required this.startAt,
    required this.padding,
    required this.onPositionChanged,
  });

  final Movie movie;
  final VideoSource source;
  final Duration startAt;
  final double padding;
  final ValueChanged<Duration> onPositionChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final related = ref.watch(relatedMoviesProvider(movie));

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const MovixAppBar(active: 'film'),
        VideoPlayerWidget(
          source: source,
          startAt: startAt,
          onPositionChanged: onPositionChanged,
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
                  Text(
                    movie.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${movie.year} - ${movie.genre}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFFD0D0D0),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const SectionTitle(title: 'Film Lainnya'),
                  const SizedBox(height: 14),
                  related.when(
                    loading: () => const LoadingSkeleton(height: 200),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (items) => GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: Responsive.compactGridColumns(context),
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 18,
                        childAspectRatio: 2 / 3,
                      ),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return MovieCard(
                          movie: item,
                          compact: true,
                          showFavorite: false,
                          onTap: () => context.push('/movie/${item.id}'),
                        );
                      },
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
