import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/movie_model.dart';
import '../providers/app_providers.dart';
import '../widgets/category_chip.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/movie_banner.dart';
import '../widgets/movie_card.dart';
import '../widgets/movie_grid.dart';
import '../widgets/movix_app_bar.dart';
import '../widgets/section_title.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollController = ScrollController();
  var _visibleCount = 4;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 360) {
      setState(() => _visibleCount += 4);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncMovies = ref.watch(moviesProvider);
    final padding = Responsive.pagePadding(context);

    return Scaffold(
      appBar: const MovixAppBar(active: 'film'),
      body: asyncMovies.when(
        loading: () => _HomeLoading(padding: padding),
        error: (error, stackTrace) =>
            Center(child: Text('Gagal memuat film: $error')),
        data: (movies) {
          final sorted = [...movies]
            ..sort((a, b) => b.rating.compareTo(a.rating));
          final trending = sorted.take(4).toList(growable: false);
          final newest = [...movies]
            ..sort(
              (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
                a.createdAt ?? DateTime(0),
              ),
            );
          final limit = _visibleCount > movies.length
              ? movies.length
              : _visibleCount;
          final visible = movies.take(limit).toList(growable: false);

          return RefreshIndicator(
            color: AppColors.yellow,
            backgroundColor: AppColors.card,
            onRefresh: () async => ref.invalidate(moviesProvider),
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(padding, 8, padding, 26),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: Responsive.maxContentWidth(context),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Koleksi Film',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(
                              'Temukan film terbaik untuk anda',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.muted),
                            ),
                            const SizedBox(height: 24),
                            const SectionTitle(title: 'Trending Sekarang'),
                            const SizedBox(height: 6),
                            if (trending.isNotEmpty)
                              MovieBanner(
                                movie: trending.first,
                                onTap: () => _openDetail(trending.first),
                                onPlay: () => context.push(
                                  '/player/${trending.first.id}',
                                ),
                              ),
                            const SizedBox(height: 12),
                            if (trending.length > 1)
                              SizedBox(
                                height: 138,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: trending.skip(1).length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 12),
                                  itemBuilder: (context, index) {
                                    final movie = trending[index + 1];
                                    return SizedBox(
                                      width: 92,
                                      child: MovieCard(
                                        movie: movie,
                                        compact: true,
                                        showFavorite: false,
                                        showYear: false,
                                        onTap: () => _openDetail(movie),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            const SizedBox(height: 14),
                            const SectionTitle(title: 'Semua Film'),
                            const SizedBox(height: 6),
                            MovieGrid(movies: visible, onMovieTap: _openDetail),
                            const SizedBox(height: 10),
                            Center(
                              child: FilledButton(
                                onPressed: visible.length >= movies.length
                                    ? null
                                    : () => setState(() => _visibleCount += 4),
                                child: Text(
                                  visible.length >= movies.length
                                      ? 'Semua Film Tampil'
                                      : 'Muat Film Lain',
                                ),
                              ),
                            ),
                            const SizedBox(height: 26),
                            const SectionTitle(title: 'New Releases'),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 168,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: newest.take(8).length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (context, index) {
                                  final movie = newest[index];
                                  return SizedBox(
                                    width: 112,
                                    child: MovieCard(
                                      movie: movie,
                                      compact: true,
                                      onTap: () => _openDetail(movie),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 26),
                            const SectionTitle(title: 'Jelajahi Kategori'),
                            const SizedBox(height: 12),
                            GridView.count(
                              crossAxisCount: Responsive.isTablet(context)
                                  ? 4
                                  : 3,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 2.8,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              children: [
                                CategoryChip(
                                  label: 'Action',
                                  icon: Icons.local_fire_department,
                                  onTap: () => context.push('/genre/action'),
                                ),
                                CategoryChip(
                                  label: 'Romance',
                                  icon: Icons.favorite,
                                  onTap: () => context.push('/genre/romance'),
                                ),
                                CategoryChip(
                                  label: 'Comedy',
                                  icon: Icons.sentiment_satisfied_alt,
                                  onTap: () => context.push('/genre/comedy'),
                                ),
                                CategoryChip(
                                  label: 'Horror',
                                  icon: Icons.dark_mode,
                                  onTap: () => context.push('/genre/horror'),
                                ),
                                CategoryChip(
                                  label: 'Sci-Fi',
                                  icon: Icons.rocket_launch,
                                  onTap: () => context.push('/genre/sci-fi'),
                                ),
                                CategoryChip(
                                  label: 'Thriller',
                                  icon: Icons.visibility,
                                  onTap: () => context.push('/genre/thriller'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openDetail(Movie movie) => context.push('/movie/${movie.id}');
}

class _HomeLoading extends StatelessWidget {
  const _HomeLoading({required this.padding});

  final double padding;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(padding),
      children: const [
        LoadingSkeleton(height: 28, width: 180),
        SizedBox(height: 12),
        LoadingSkeleton(height: 135),
        SizedBox(height: 22),
        LoadingSkeleton(height: 24, width: 140),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: LoadingSkeleton(height: 250)),
            SizedBox(width: 16),
            Expanded(child: LoadingSkeleton(height: 250)),
          ],
        ),
      ],
    );
  }
}
