class VideoSource {
  const VideoSource({
    required this.url,
    required this.qualities,
    required this.type,
    this.subtitleUrl,
  });

  final String url;
  final Map<String, String> qualities;
  final VideoSourceType type;
  final String? subtitleUrl;

  bool get isArchiveEmbed => type == VideoSourceType.archiveEmbed;
  bool get isDirectVideo => type == VideoSourceType.directVideo;
}

enum VideoSourceType { archiveEmbed, directVideo }
