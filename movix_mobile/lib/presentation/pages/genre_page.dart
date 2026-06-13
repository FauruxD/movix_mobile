import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/responsive.dart';
import '../providers/app_providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/genre_card.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/movix_app_bar.dart';

class GenrePage extends ConsumerWidget {
  const GenrePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final genres = ref.watch(genresProvider);
    final padding = Responsive.pagePadding(context);

    return Scaffold(
      appBar: const MovixAppBar(active: 'genre'),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.maxContentWidth(context),
          ),
          child: ListView(
            padding: EdgeInsets.fromLTRB(padding, 20, padding, 30),
            children: [
              Text(
                'Temukan Film Favorit Anda',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Berdasarkan Genre Yang Anda Sukai',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 18),
              genres.when(
                loading: () => const Column(
                  children: [
                    LoadingSkeleton(height: 300),
                    SizedBox(height: 14),
                    LoadingSkeleton(height: 300),
                  ],
                ),
                error: (error, stackTrace) =>
                    EmptyState(title: 'Gagal memuat genre', message: '$error'),
                data: (items) => GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsive.isTablet(context) ? 2 : 1,
                    crossAxisSpacing: 18,
                    mainAxisSpacing: 18,
                    childAspectRatio: Responsive.isTablet(context)
                        ? 1.15
                        : 0.93,
                  ),
                  itemBuilder: (context, index) {
                    final genre = items[index];
                    return GenreCard(
                      genre: genre,
                      onTap: () => context.push('/genre/${genre.slug}'),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
