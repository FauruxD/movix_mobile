import '../../core/constants/app_assets.dart';
import '../datasources/movie_remote_datasource.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';

class MovieRepository {
  MovieRepository({required MovieRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final MovieRemoteDataSource _remoteDataSource;

  Future<List<Movie>> getMovies({int page = 1, int limit = 20}) async {
    return _remoteDataSource.fetchMovies(page: page, limit: limit);
  }

  Future<List<Movie>> getAllMovies() async {
    final firstPage = await getMovies(page: 1, limit: 100);
    return firstPage;
  }

  Future<Movie?> getMovieById(String id) async {
    return _remoteDataSource.fetchMovie(id);
  }

  Future<List<Movie>> searchMovies(String query) async {
    final keyword = query.trim().toLowerCase();
    if (keyword.isEmpty) return const [];
    return _remoteDataSource.fetchMovies(query: keyword, limit: 100);
  }

  Future<List<Movie>> relatedMovies(Movie movie, {int limit = 6}) async {
    final movies = await getAllMovies();
    final primary = movie.primaryGenre.toLowerCase();
    final related = movies.where((item) {
      return item.id != movie.id && item.genre.toLowerCase().contains(primary);
    }).toList();

    if (related.length >= limit) {
      return related.take(limit).toList(growable: false);
    }

    final fillers = movies.where(
      (item) => item.id != movie.id && !related.any((r) => r.id == item.id),
    );
    return [...related, ...fillers].take(limit).toList(growable: false);
  }

  Future<List<MovieGenre>> genres() async {
    final remoteGenres = await _remoteDataSource.fetchGenres();
    final specs = const [
      (
        'action',
        'Action',
        'Film penuh adrenalin dengan aksi mendebarkan',
        AppAssets.genreAction,
      ),
      (
        'drama',
        'Drama',
        'Cerita mendalam yang menyentuh hati',
        AppAssets.genreDrama,
      ),
      (
        'comedy',
        'Comedy',
        'Film lucu yang menghibur dan menyenangkan',
        AppAssets.genreComedy,
      ),
      (
        'horror',
        'Horror',
        'Film menegangkan yang bikin merinding',
        AppAssets.genreHorror,
      ),
      (
        'romance',
        'Romance',
        'Kisah cinta yang menyentuh perasaan',
        AppAssets.genreRomance,
      ),
      (
        'animation',
        'Animation',
        'Film animasi untuk semua kalangan',
        AppAssets.genreAnimation,
      ),
      (
        'thriller',
        'Thriller',
        'Film penuh teka-teki dan ketegangan',
        AppAssets.genreThriller,
      ),
      (
        'sci-fi',
        'Sci-Fi',
        'Film fiksi ilmiah bertema teknologi masa depan',
        AppAssets.genreSciFi,
      ),
    ];

    return specs
        .map((spec) {
          final total = remoteGenres
              .where((genre) => genre.slug == spec.$1)
              .fold<int>(0, (sum, genre) => sum + genre.total);
          return MovieGenre(
            slug: spec.$1,
            name: spec.$2,
            description: spec.$3,
            imagePath: spec.$4,
            total: total,
          );
        })
        .toList(growable: false);
  }

  Future<List<Movie>> byGenre(String slug) async {
    return _remoteDataSource.fetchMovies(genre: slug, limit: 100);
  }
}
