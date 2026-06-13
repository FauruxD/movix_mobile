import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../presentation/pages/admin_dashboard_page.dart';
import '../presentation/pages/detail_movie_page.dart';
import '../presentation/pages/favorites_page.dart';
import '../presentation/pages/genre_movies_page.dart';
import '../presentation/pages/genre_page.dart';
import '../presentation/pages/home_page.dart';
import '../presentation/pages/login_page.dart';
import '../presentation/pages/player_page.dart';
import '../presentation/pages/search_page.dart';
import '../presentation/providers/app_providers.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/home'),
      GoRoute(
        path: '/home',
        pageBuilder: (context, state) => _page(state, const HomePage()),
      ),
      GoRoute(
        path: '/search',
        pageBuilder: (context, state) => _page(state, const SearchPage()),
      ),
      GoRoute(
        path: '/movie/:id',
        pageBuilder: (context, state) => _page(
          state,
          DetailMoviePage(movieId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/favorites',
        pageBuilder: (context, state) => _page(state, const FavoritesPage()),
      ),
      GoRoute(
        path: '/player/:id',
        pageBuilder: (context, state) =>
            _page(state, PlayerPage(movieId: state.pathParameters['id'] ?? '')),
      ),
      GoRoute(
        path: '/genre',
        pageBuilder: (context, state) => _page(state, const GenrePage()),
      ),
      GoRoute(
        path: '/genre/:slug',
        pageBuilder: (context, state) => _page(
          state,
          GenreMoviesPage(slug: state.pathParameters['slug'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _page(state, const LoginPage()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) => _page(state, const RegisterPage()),
      ),
      GoRoute(
        path: '/admin',
        pageBuilder: (context, state) =>
            _page(state, const AdminDashboardPage()),
      ),
    ],
    redirect: (context, state) {
      final location = state.uri.path;
      final authState = auth.value;
      final isChecking = auth.isLoading || authState?.isChecking == true;
      final isAuthRoute = location == '/login' || location == '/register';

      if (isChecking) return null;

      if (location == '/admin' && authState?.isAdmin != true) {
        return '/login?mode=admin';
      }

      if (isAuthRoute && authState?.isAuthenticated == true) {
        return authState!.isAdmin ? '/admin' : '/home';
      }

      return null;
    },
    errorBuilder: (context, state) => const HomePage(),
  );
});

CustomTransitionPage<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}
