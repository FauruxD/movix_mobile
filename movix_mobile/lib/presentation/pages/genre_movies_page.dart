import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/responsive.dart';
import '../providers/app_providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/movie_grid.dart';
import '../widgets/movix_app_bar.dart';

class GenreMoviesPage extends ConsumerWidget {
  const GenreMoviesPage({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movies = ref.watch(genreMoviesProvider(slug));
    final padding = Responsive.pagePadding(context);
    final title = slug
        .split('-')
        .map(
          (part) => part.isEmpty
              ? part
              : '${part[0].toUpperCase()}${part.substring(1)}',
        )
        .join(' ');

    return Scaffold(
      appBar: const MovixAppBar(active: 'genre'),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.maxContentWidth(context),
          ),
          child: ListView(
            padding: EdgeInsets.fromLTRB(padding, 14, padding, 30),
            children: [
              InkWell(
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
              const SizedBox(height: 18),
              Text(
                'Daftar Film dalam Genre Ini',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 24),
              movies.when(
                loading: () => const Row(
                  children: [
                    Expanded(child: LoadingSkeleton(height: 240)),
                    SizedBox(width: 14),
                    Expanded(child: LoadingSkeleton(height: 240)),
                    SizedBox(width: 14),
                    Expanded(child: LoadingSkeleton(height: 240)),
                  ],
                ),
                error: (error, stackTrace) =>
                    EmptyState(title: 'Gagal memuat $title', message: '$error'),
                data: (items) {
                  if (items.isEmpty) {
                    return EmptyState(
                      title: 'Belum ada film $title',
                      message: 'Silakan pilih genre lain.',
                    );
                  }
                  return MovieGrid(
                    movies: items,
                    compact: true,
                    showFavorite: false,
                    onMovieTap: (movie) => context.push('/movie/${movie.id}'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
