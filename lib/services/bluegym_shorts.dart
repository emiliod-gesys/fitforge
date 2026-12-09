import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

/// Pestaña pública de Shorts del canal. De aquí se leen los ids para
/// abrirlos en el reproductor oficial de YouTube.
const bluegymShortsPageUrl = 'https://www.youtube.com/@Bluegymanimation/shorts';

final _shelfId = RegExp(r'shorts-shelf-item-([A-Za-z0-9_-]{11})');

/// Ids de los shorts que YouTube pinta en la estantería del canal.
List<String> parseBluegymShortIds(String page) {
  final ids = <String>[];
  final seen = <String>{};
  for (final match in _shelfId.allMatches(page)) {
    final id = match.group(1)!;
    if (seen.add(id)) ids.add(id);
  }
  return ids;
}

/// Elige un short. Si hay más de uno, no repite [except].
String? pickBluegymShort(
  List<String> ids, {
  String? except,
  int Function(int max)? nextIndex,
}) {
  if (ids.isEmpty) return null;
  final pool = except != null && ids.length > 1
      ? [
          for (final id in ids)
            if (id != except) id
        ]
      : ids;
  if (pool.isEmpty) return null;
  final roll = nextIndex ?? Random().nextInt;
  return pool[roll(pool.length)];
}

/// Origen que el reproductor envía como referer. YouTube rechaza el embed
/// (error 153) si la petición llega sin uno.
const bluegymEmbedOrigin = 'https://forgen.app';

/// Reproductor oficial de un short, en vertical y en bucle.
Uri bluegymShortEmbedUri(String videoId) {
  return Uri.https('www.youtube.com', '/embed/$videoId', {
    'autoplay': '1',
    'playsinline': '1',
    'rel': '0',
    'modestbranding': '1',
    'loop': '1',
    'playlist': videoId,
    'origin': bluegymEmbedOrigin,
  });
}

/// Página local con un solo reproductor. [playShort] cambia el video sin
/// destruirlo, para no cerrar la pista de audio al pedir otro short.
String bluegymShortEmbedHtml(String videoId) {
  final id = jsonEncode(videoId);
  final origin = jsonEncode(bluegymEmbedOrigin);
  return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
  <meta name="referrer" content="strict-origin-when-cross-origin">
  <style>
    html, body { margin: 0; height: 100%; background: #000; overflow: hidden; }
    #player, iframe { width: 100%; height: 100%; border: 0; display: block; }
  </style>
</head>
<body>
  <div id="player"></div>
  <script src="https://www.youtube.com/iframe_api"></script>
  <script>
    var player;
    var queued = null;
    var keepSound = true;
    function onYouTubeIframeAPIReady() {
      player = new YT.Player('player', {
        width: '100%',
        height: '100%',
        videoId: $id,
        playerVars: {
          autoplay: 1,
          playsinline: 1,
          rel: 0,
          modestbranding: 1,
          loop: 1,
          playlist: $id,
          origin: $origin,
          enablejsapi: 1
        },
        events: {
          onReady: function(e) { e.target.unMute(); e.target.playVideo(); },
          onStateChange: function(e) {
            if (e.data === 0) { player.seekTo(0); player.playVideo(); }
            if (e.data === 1 && keepSound) { player.unMute(); keepSound = false; }
          }
        }
      });
      if (queued) { var next = queued; queued = null; playShort(next); }
    }
    function playShort(nextId) {
      if (!player || !player.loadVideoById) { queued = nextId; return; }
      keepSound = true;
      player.loadVideoById(nextId);
      player.unMute();
      player.playVideo();
    }
    if (window.__pendingShort) {
      var pending = window.__pendingShort;
      window.__pendingShort = null;
      playShort(pending);
    }
  </script>
</body>
</html>
''';
}

class BluegymShortsCatalog {
  BluegymShortsCatalog({http.Client? client, DateTime Function()? now})
      : _client = client,
        _now = now ?? DateTime.now;

  final http.Client? _client;
  final DateTime Function() _now;

  static const cacheFor = Duration(hours: 6);

  List<String>? _ids;
  DateTime? _fetchedAt;

  Future<List<String>> load() async {
    final cached = _ids;
    final fetchedAt = _fetchedAt;
    if (cached != null &&
        cached.isNotEmpty &&
        fetchedAt != null &&
        _now().difference(fetchedAt) < cacheFor) {
      return cached;
    }

    final ownsClient = _client == null;
    final client = _client ?? http.Client();
    try {
      final response = await client.get(
        Uri.parse(bluegymShortsPageUrl),
        headers: const {
          'User-Agent':
              'Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 '
                  '(KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36',
          'Accept-Language': 'es-MX,es;q=0.9,en;q=0.8',
        },
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw const BluegymShortsException();
      }
      final ids = parseBluegymShortIds(response.body);
      if (ids.isEmpty) {
        if (cached != null && cached.isNotEmpty) return cached;
        throw const BluegymShortsException();
      }
      _ids = ids;
      _fetchedAt = _now();
      return ids;
    } catch (_) {
      if (cached != null && cached.isNotEmpty) return cached;
      rethrow;
    } finally {
      if (ownsClient) client.close();
    }
  }
}

class BluegymShortsException implements Exception {
  const BluegymShortsException();
}

/// Una sola lista en memoria para no pedir el canal en cada short.
final bluegymShortsCatalog = BluegymShortsCatalog();
