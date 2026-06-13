import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../providers/app_providers.dart';
import '../widgets/custom_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/movie_grid.dart';
import '../widgets/movix_app_bar.dart';
import '../widgets/section_title.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteMoviesProvider);
    final allMovies = ref.watch(moviesProvider);
    final padding = Responsive.pagePadding(context);

    return Scaffold(
      appBar: const MovixAppBar(active: 'favorite'),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.maxContentWidth(context),
          ),
          child: ListView(
            padding: EdgeInsets.fromLTRB(padding, 20, padding, 34),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SectionTitle(
                      title: 'Film Favorit',
                      subtitle: 'Koleksi film yang telah anda simpan',
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.amber,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${favorites.length} Film',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (favorites.isEmpty)
                EmptyState(
                  title: 'Belum ada film favorit',
                  message: 'Tambahkan film dari halaman detail.',
                  action: CustomButton(
                    label: 'Jelajahi Film',
                    onPressed: () => context.go('/home'),
                  ),
                )
              else
                MovieGrid(
                  movies: favorites,
                  onMovieTap: (movie) => context.push('/movie/${movie.id}'),
                ),
              const SizedBox(height: 42),
              const SectionTitle(
                title: 'Rekomendasi Untukmu',
                subtitle: 'Rekomendasi Film Untuk Anda',
              ),
              const SizedBox(height: 18),
              allMovies.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (movies) {
                  final recs = movies
                      .where(
                        (movie) => !favorites.any((fav) => fav.id == movie.id),
                      )
                      .take(4)
                      .toList();
                  return MovieGrid(
                    movies: recs,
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
