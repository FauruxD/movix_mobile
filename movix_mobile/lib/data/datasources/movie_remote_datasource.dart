import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';

class MovieRemoteDataSource {
  MovieRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Movie>> fetchMovies({
    int page = 1,
    int limit = 20,
    String? query,
    String? genre,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      ApiConstants.moviesEndpoint,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (query != null && query.isNotEmpty) 'q': query,
        if (genre != null && genre.isNotEmpty) 'genre': genre,
      },
    );

    final data = response.data ?? const [];
    return data
        .whereType<Map>()
        .map((item) => Movie.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  Future<Movie> fetchMovie(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${ApiConstants.moviesEndpoint}/$id',
    );
    return Movie.fromJson(response.data ?? <String, dynamic>{});
  }

  Future<List<MovieGenre>> fetchGenres() async {
    final response = await _dio.get<List<dynamic>>(
      '${ApiConstants.moviesEndpoint}/genres',
    );

    return (response.data ?? const [])
        .whereType<Map>()
        .map((item) {
          final map = Map<String, dynamic>.from(item);
          return MovieGenre(
            slug: '${map['slug'] ?? ''}',
            name: '${map['name'] ?? ''}',
            description: '',
            imagePath: '',
            total: int.tryParse('${map['total'] ?? 0}') ?? 0,
          );
        })
        .toList(growable: false);
  }
}
