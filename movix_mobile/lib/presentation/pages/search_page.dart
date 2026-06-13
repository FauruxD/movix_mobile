import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/debouncer.dart';
import '../../core/utils/responsive.dart';
import '../providers/app_providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/movie_grid.dart';
import '../widgets/movix_app_bar.dart';
import '../widgets/movix_search_bar.dart';
import '../widgets/section_title.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _debouncer = Debouncer();
  var _query = '';

  @override
  void dispose() {
    _controller.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = Responsive.pagePadding(context);
    final recent = ref.watch(recentSearchesProvider);
    final results = ref.watch(searchMoviesProvider(_query));

    return Scaffold(
      appBar: const MovixAppBar(active: 'film', showSearch: false),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.maxContentWidth(context),
            ),
            child: ListView(
              padding: EdgeInsets.fromLTRB(padding, 16, padding, 28),
              children: [
                Text(
                  'Cari Film',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                MovixSearchBar(
                  controller: _controller,
                  onChanged: (value) => _debouncer.run(
                    () => setState(() => _query = value.trim()),
                  ),
                  onSubmitted: _saveSearch,
                ),
                const SizedBox(height: 22),
                if (_query.isEmpty) ...[
                  SectionTitle(
                    title: 'Recent Searches',
                    trailing: recent.isEmpty
                        ? null
                        : TextButton(
                            onPressed: () => ref
                                .read(recentSearchesProvider.notifier)
                                .clear(),
                            child: const Text('Hapus'),
                          ),
                  ),
                  const SizedBox(height: 10),
                  if (recent.isEmpty)
                    const EmptyState(
                      title: 'Belum ada pencarian',
                      message: 'Film yang Anda cari akan muncul di sini.',
                    )
                  else
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: recent
                          .map((item) {
                            return ActionChip(
                              backgroundColor: AppColors.card,
                              label: Text(item),
                              onPressed: () {
                                _controller.text = item;
                                setState(() => _query = item);
                              },
                            );
                          })
                          .toList(growable: false),
                    ),
                ] else ...[
                  SectionTitle(
                    title: 'Hasil Pencarian',
                    subtitle: 'Menampilkan film untuk "$_query"',
                  ),
                  const SizedBox(height: 12),
                  results.when(
                    loading: () => const Row(
                      children: [
                        Expanded(child: LoadingSkeleton(height: 250)),
                        SizedBox(width: 16),
                        Expanded(child: LoadingSkeleton(height: 250)),
                      ],
                    ),
                    error: (error, stackTrace) =>
                        EmptyState(title: 'Gagal mencari', message: '$error'),
                    data: (movies) {
                      if (movies.isEmpty) {
                        return const EmptyState(
                          title: 'Tidak ada film ditemukan',
                          message:
                              'Coba kata kunci lain atau pilih genre dari halaman utama.',
                        );
                      }
                      return MovieGrid(
                        movies: movies,
                        onMovieTap: (movie) {
                          _saveSearch(_query);
                          context.push('/movie/${movie.id}');
                        },
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _saveSearch(String value) {
    final query = value.trim();
    if (query.isEmpty) return;
    ref.read(recentSearchesProvider.notifier).add(query);
  }
}
