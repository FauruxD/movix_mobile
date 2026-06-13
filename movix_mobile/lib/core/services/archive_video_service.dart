import 'package:dio/dio.dart';

import '../../data/models/movie_model.dart';
import '../../data/models/video_source_model.dart';
import '../constants/api_constants.dart';

class ArchiveVideoService {
  ArchiveVideoService(this._dio);

  final Dio _dio;

  Future<VideoSource> resolve(Movie movie) async {
    final directUrl = movie.videoPath;
    if (directUrl.startsWith('http') && _looksPlayable(directUrl)) {
      return VideoSource(
        url: directUrl,
        qualities: {'Auto': directUrl},
        type: VideoSourceType.directVideo,
        subtitleUrl: movie.subtitleUrl,
      );
    }

    if (directUrl.contains('archive.org/embed')) {
      return VideoSource(
        url: directUrl,
        qualities: {'Archive': directUrl},
        type: VideoSourceType.archiveEmbed,
        subtitleUrl: movie.subtitleUrl,
      );
    }

    final explicitEmbed = movie.archiveEmbedUrl;
    if (explicitEmbed != null && explicitEmbed.isNotEmpty) {
      return VideoSource(
        url: explicitEmbed,
        qualities: {'Archive': explicitEmbed},
        type: VideoSourceType.archiveEmbed,
        subtitleUrl: movie.subtitleUrl,
      );
    }

    final identifier = movie.archiveIdentifier;
    if (identifier.isEmpty) {
      return VideoSource(
        url: movie.archiveEmbedUrl ?? directUrl,
        qualities: {'Archive': movie.archiveEmbedUrl ?? directUrl},
        type: VideoSourceType.archiveEmbed,
        subtitleUrl: movie.subtitleUrl,
      );
    }

    if (!directUrl.startsWith('http')) {
      final embed = ApiConstants.archiveEmbedUrl(identifier);
      return VideoSource(
        url: embed,
        qualities: {'Archive': embed},
        type: VideoSourceType.archiveEmbed,
        subtitleUrl: movie.subtitleUrl,
      );
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.archiveMetadataUrl(identifier),
      );
      final files = (response.data?['files'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      final videoFiles = files
          .where((file) => _isVideoFile('${file['name'] ?? ''}'))
          .toList();
      videoFiles.sort(
        (a, b) => _qualityRank(
          '${b['name']}',
        ).compareTo(_qualityRank('${a['name']}')),
      );

      if (videoFiles.isNotEmpty) {
        final qualities = <String, String>{};
        for (final file in videoFiles.take(5)) {
          final name = '${file['name']}';
          qualities[_qualityLabel(name)] = _downloadUrl(identifier, name);
        }
        final url = qualities.values.first;
        final subtitle = movie.subtitleUrl ?? _subtitleUrl(identifier, files);
        return VideoSource(
          url: url,
          qualities: qualities,
          type: VideoSourceType.directVideo,
          subtitleUrl: subtitle,
        );
      }
    } catch (_) {
      // CI4 accepts Archive identifiers; if metadata is unavailable, keep a
      // deterministic embed URL so the caller can still present useful context.
    }

    final embed =
        movie.archiveEmbedUrl ?? ApiConstants.archiveEmbedUrl(identifier);
    return VideoSource(
      url: embed,
      qualities: {'Archive': embed},
      type: VideoSourceType.archiveEmbed,
      subtitleUrl: movie.subtitleUrl,
    );
  }

  bool _looksPlayable(String url) {
    final lower = url.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.m3u8') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.mov');
  }

  bool _isVideoFile(String name) {
    final lower = name.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.m4v') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.ogv') ||
        lower.endsWith('.m3u8');
  }

  String _downloadUrl(String identifier, String name) {
    return 'https://archive.org/download/$identifier/${Uri.encodeComponent(name)}';
  }

  int _qualityRank(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('1080')) return 1080;
    if (lower.contains('720')) return 720;
    if (lower.contains('480')) return 480;
    if (lower.contains('360')) return 360;
    if (lower.contains('h.264') || lower.contains('h264')) return 700;
    return 240;
  }

  String _qualityLabel(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('1080')) return '1080p';
    if (lower.contains('720')) return '720p';
    if (lower.contains('480')) return '480p';
    if (lower.contains('360')) return '360p';
    if (lower.contains('h.264') || lower.contains('h264')) return 'H.264';
    if (lower.endsWith('.webm')) return 'WebM';
    return 'Auto';
  }

  String? _subtitleUrl(String identifier, List<Map<String, dynamic>> files) {
    for (final file in files) {
      final name = '${file['name'] ?? ''}';
      final lower = name.toLowerCase();
      if (lower.endsWith('.vtt') || lower.endsWith('.srt')) {
        return _downloadUrl(identifier, name);
      }
    }
    return null;
  }
}
