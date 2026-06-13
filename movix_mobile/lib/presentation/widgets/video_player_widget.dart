import 'dart:convert';

import 'package:better_player/better_player.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/video_source_model.dart';
import 'archive_embed_web_player.dart';

class VideoPlayerWidget extends StatelessWidget {
  const VideoPlayerWidget({
    super.key,
    required this.source,
    this.startAt = Duration.zero,
    this.onPositionChanged,
  });

  final VideoSource source;
  final Duration startAt;
  final ValueChanged<Duration>? onPositionChanged;

  @override
  Widget build(BuildContext context) {
    if (source.isArchiveEmbed) {
      return ArchiveEmbedPlayerWidget(source: source);
    }

    return BetterVideoPlayerWidget(
      source: source,
      startAt: startAt,
      onPositionChanged: onPositionChanged,
    );
  }
}

class BetterVideoPlayerWidget extends StatefulWidget {
  const BetterVideoPlayerWidget({
    super.key,
    required this.source,
    required this.startAt,
    this.onPositionChanged,
  });

  final VideoSource source;
  final Duration startAt;
  final ValueChanged<Duration>? onPositionChanged;

  @override
  State<BetterVideoPlayerWidget> createState() =>
      _BetterVideoPlayerWidgetState();
}

class _BetterVideoPlayerWidgetState extends State<BetterVideoPlayerWidget> {
  late final BetterPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BetterPlayerController(
      BetterPlayerConfiguration(
        autoPlay: false,
        startAt: widget.startAt,
        aspectRatio: 16 / 9,
        fit: BoxFit.contain,
        deviceOrientationsOnFullScreen: const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ],
        deviceOrientationsAfterFullScreen: const [DeviceOrientation.portraitUp],
        placeholder: const Center(
          child: CircularProgressIndicator(color: AppColors.yellow),
        ),
        controlsConfiguration: const BetterPlayerControlsConfiguration(
          controlBarColor: Color(0xDD000000),
          iconsColor: Colors.white,
          textColor: Colors.white,
          progressBarPlayedColor: AppColors.yellow,
          progressBarHandleColor: AppColors.yellow,
          progressBarBufferedColor: Colors.white54,
          progressBarBackgroundColor: Colors.white24,
          loadingColor: AppColors.yellow,
          enableQualities: true,
          enableSubtitles: true,
          enableFullscreen: true,
          enablePlaybackSpeed: true,
        ),
        eventListener: (event) {
          final position = _controller.videoPlayerController?.value.position;
          if (position != null &&
              event.betterPlayerEventType == BetterPlayerEventType.progress) {
            widget.onPositionChanged?.call(position);
          }
        },
      ),
      betterPlayerDataSource: BetterPlayerDataSource.network(
        widget.source.url,
        qualities: widget.source.qualities.length > 1
            ? widget.source.qualities
            : null,
        subtitles: widget.source.subtitleUrl == null
            ? null
            : BetterPlayerSubtitlesSource.single(
                type: BetterPlayerSubtitlesSourceType.network,
                name: 'Subtitle',
                url: widget.source.subtitleUrl,
              ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: BetterPlayer(controller: _controller),
    );
  }
}

class ArchiveEmbedPlayerWidget extends StatefulWidget {
  const ArchiveEmbedPlayerWidget({super.key, required this.source});

  final VideoSource source;

  @override
  State<ArchiveEmbedPlayerWidget> createState() =>
      _ArchiveEmbedPlayerWidgetState();
}

class _ArchiveEmbedPlayerWidgetState extends State<ArchiveEmbedPlayerWidget> {
  WebViewController? _controller;
  var _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _isLoading = false;
      return;
    }

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => setState(() => _isLoading = false),
          onWebResourceError: (error) {
            if (!mounted) return;
            setState(() {
              _isLoading = false;
              _error = error.description;
            });
          },
        ),
      )
      ..loadHtmlString(_archiveHtml(widget.source.url));
  }

  @override
  void dispose() {
    if (!kIsWeb) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final controller = _controller;
        final player = Stack(
          fit: StackFit.expand,
          children: [
            if (kIsWeb)
              buildArchiveEmbedWebPlayer(widget.source.url)
            else if (controller != null)
              WebViewWidget(controller: controller),
            if (_isLoading)
              Container(
                color: Colors.black,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(color: AppColors.yellow),
              ),
            if (_error != null)
              Container(
                color: Colors.black,
                padding: const EdgeInsets.all(18),
                alignment: Alignment.center,
                child: Text(
                  'Gagal memuat embed Archive.org: $_error',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
              ),
          ],
        );

        if (constraints.hasBoundedHeight) {
          return player;
        }

        return AspectRatio(aspectRatio: 16 / 9, child: player);
      },
    );
  }

  String _archiveHtml(String embedUrl) {
    final src = const HtmlEscape().convert(embedUrl);
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0">
  <style>
    html, body {
      margin: 0;
      padding: 0;
      width: 100%;
      height: 100%;
      overflow: hidden;
      background: #000;
    }
    iframe {
      position: fixed;
      inset: 0;
      width: 100%;
      height: 100%;
      border: 0;
      background: #000;
    }
  </style>
</head>
<body>
  <iframe src="$src" allow="autoplay; fullscreen; picture-in-picture" allowfullscreen webkitallowfullscreen mozallowfullscreen></iframe>
</body>
</html>
''';
  }
}
