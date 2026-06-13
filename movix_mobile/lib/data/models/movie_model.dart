import '../../core/constants/api_constants.dart';

class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.genre,
    required this.year,
    required this.videoPath,
    required this.posterPath,
    required this.rating,
    required this.description,
    this.backdropPath,
    this.subtitleUrl,
    this.archiveEmbedUrl,
    this.createdAt,
  });

  final String id;
  final String title;
  final String genre;
  final int year;
  final String videoPath;
  final String posterPath;
  final double rating;
  final String description;
  final String? backdropPath;
  final String? subtitleUrl;
  final String? archiveEmbedUrl;
  final DateTime? createdAt;

  List<String> get genres {
    return genre
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  String get primaryGenre => genres.isEmpty ? genre : genres.first;

  String get displayPoster => ApiConstants.posterUrl(posterPath);

  String get displayBackdrop {
    final backdrop = backdropPath;
    if (backdrop == null || backdrop.isEmpty) return displayPoster;
    return ApiConstants.posterUrl(backdrop);
  }

  String get archiveIdentifier {
    if (videoPath.startsWith('http')) {
      final uri = Uri.tryParse(videoPath);
      final parts = uri?.pathSegments ?? const <String>[];
      final index = parts.indexOf('download');
      if (index >= 0 && parts.length > index + 1) return parts[index + 1];
    }
    return videoPath;
  }

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: '${json['id'] ?? json['movie_id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      genre: '${json['genre'] ?? '-'}',
      year: int.tryParse('${json['year'] ?? ''}') ?? 0,
      videoPath: '${json['video_path'] ?? json['videoPath'] ?? ''}',
      posterPath: '${json['poster_path'] ?? json['posterPath'] ?? ''}',
      rating: double.tryParse('${json['rating'] ?? 0}') ?? 0,
      description: '${json['description'] ?? ''}',
      backdropPath:
          json['backdrop_path'] as String? ?? json['backdropPath'] as String?,
      subtitleUrl:
          json['subtitle_url'] as String? ?? json['subtitleUrl'] as String?,
      archiveEmbedUrl:
          json['archive_embed_url'] as String? ??
          json['archiveEmbedUrl'] as String?,
      createdAt: DateTime.tryParse(
        '${json['created_at'] ?? json['createdAt'] ?? ''}',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'genre': genre,
      'year': year,
      'video_path': videoPath,
      'poster_path': posterPath,
      'rating': rating,
      'description': description,
      'backdrop_path': backdropPath,
      'subtitle_url': subtitleUrl,
      'archive_embed_url': archiveEmbedUrl,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Movie copyWith({
    String? id,
    String? title,
    String? genre,
    int? year,
    String? videoPath,
    String? posterPath,
    double? rating,
    String? description,
    String? backdropPath,
    String? subtitleUrl,
    String? archiveEmbedUrl,
    DateTime? createdAt,
  }) {
    return Movie(
      id: id ?? this.id,
      title: title ?? this.title,
      genre: genre ?? this.genre,
      year: year ?? this.year,
      videoPath: videoPath ?? this.videoPath,
      posterPath: posterPath ?? this.posterPath,
      rating: rating ?? this.rating,
      description: description ?? this.description,
      backdropPath: backdropPath ?? this.backdropPath,
      subtitleUrl: subtitleUrl ?? this.subtitleUrl,
      archiveEmbedUrl: archiveEmbedUrl ?? this.archiveEmbedUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
