import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/l10n_extensions.dart';
import '../../services/bluegym_shorts.dart';
import '../../widgets/fitforge_app_bar.dart';

class BluegymShortsScreen extends StatefulWidget {
  const BluegymShortsScreen({super.key, this.catalog});

  final BluegymShortsCatalog? catalog;

  @override
  State<BluegymShortsScreen> createState() => _BluegymShortsScreenState();
}

class _BluegymShortsScreenState extends State<BluegymShortsScreen> {
  late final BluegymShortsCatalog _catalog =
      widget.catalog ?? bluegymShortsCatalog;

  List<String> _ids = const [];
  String? _videoId;
  String? _documentId;
  bool _failed = false;
  bool _playerLoading = true;
  InAppWebViewController? _player;

  @override
  void initState() {
    super.initState();
    _openRandom();
  }

  Future<void> _openRandom({String? except}) async {
    final switching = _player != null && _videoId != null;
    if (!switching && (_failed || !_playerLoading)) {
      setState(() {
        _failed = false;
        _playerLoading = true;
      });
    }
    try {
      final ids = _ids.isNotEmpty ? _ids : await _catalog.load();
      if (!mounted) return;
      final next = pickBluegymShort(ids, except: except ?? _videoId);
      final player = _player;
      // El mismo WebView cambia de short. Crear uno nuevo cierra la pista
      // de audio y el siguiente video se queda sin sonido.
      if (next != null && player != null) {
        setState(() {
          _ids = ids;
          _videoId = next;
          _failed = false;
          _playerLoading = false;
        });
        await player.evaluateJavascript(source: _playShortCall(next));
        return;
      }
      setState(() {
        _ids = ids;
        _documentId ??= next;
        _videoId = next;
        _failed = next == null;
        _playerLoading = next != null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = _videoId == null;
        _playerLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final videoId = _videoId;

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: FitForgeAppBar(
        title: 'BlueGym Animation',
        actions: [
          IconButton(
            tooltip: l10n.bluegymShortsAnother,
            onPressed:
                videoId == null ? null : () => _openRandom(except: videoId),
            icon: const Icon(Icons.shuffle_rounded),
          ),
        ],
      ),
      body: videoId == null
          ? _Status(
              loading: !_failed,
              message: l10n.bluegymShortsLoadFailed,
              retryLabel: l10n.bluegymShortsRetry,
              onRetry: _openRandom,
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final frame = _shortFrame(constraints);
                final documentId = _documentId ?? videoId;
                return Center(
                  child: SizedBox(
                    width: frame.width,
                    height: frame.height,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        InAppWebView(
                          initialData: InAppWebViewInitialData(
                            data: bluegymShortEmbedHtml(documentId),
                            baseUrl: WebUri('$bluegymEmbedOrigin/'),
                            historyUrl: WebUri('$bluegymEmbedOrigin/'),
                          ),
                          onWebViewCreated: (controller) {
                            _player = controller;
                            final current = _videoId;
                            if (current != null && current != documentId) {
                              controller.evaluateJavascript(
                                source: _playShortCall(current),
                              );
                            }
                          },
                          initialSettings: InAppWebViewSettings(
                            javaScriptEnabled: true,
                            domStorageEnabled: true,
                            thirdPartyCookiesEnabled: true,
                            mediaPlaybackRequiresUserGesture: false,
                            allowsInlineMediaPlayback: true,
                            iframeAllow:
                                'autoplay; fullscreen; encrypted-media',
                            iframeAllowFullscreen: true,
                            transparentBackground: false,
                            useHybridComposition: true,
                            supportZoom: false,
                          ),
                          onLoadStop: (_, __) {
                            if (!mounted || !_playerLoading) return;
                            setState(() => _playerLoading = false);
                          },
                          onReceivedError: (_, request, error) {
                            if (request.isForMainFrame != true) return;
                            if (error.type == WebResourceErrorType.CANCELLED) {
                              return;
                            }
                            if (!mounted || !_playerLoading) return;
                            setState(() => _playerLoading = false);
                          },
                        ),
                        if (_playerLoading)
                          const ColoredBox(
                            color: AppColors.black,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.cobalt,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

String _playShortCall(String videoId) {
  final encoded = jsonEncode(videoId);
  return '''
if (typeof playShort === "function") {
  playShort($encoded);
} else {
  window.__pendingShort = $encoded;
}
''';
}

Size _shortFrame(BoxConstraints constraints) {
  var width = constraints.maxWidth;
  var height = width * 16 / 9;
  if (height > constraints.maxHeight) {
    height = constraints.maxHeight;
    width = height * 9 / 16;
  }
  return Size(width, height);
}

class _Status extends StatelessWidget {
  const _Status({
    required this.loading,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final bool loading;
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.cobalt),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}
