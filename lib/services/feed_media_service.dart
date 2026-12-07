import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/social_feed.dart';
import '../core/utils/feed_image_compressor.dart';

/// Subida de imágenes del feed a Supabase Storage (`feed-media`).
class FeedMediaService {
  FeedMediaService({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _bucket = 'feed-media';
  static const _signedUrlTtl = SocialFeed.maxAge;

  String? get _userId => _client.auth.currentUser?.id;

  Future<String> uploadFeedImage(File file) async {
    final uid = _userId;
    if (uid == null) throw StateError('not_authenticated');

    final compressed = await FeedImageCompressor.compressForUpload(file);
    if (compressed == null) throw StateError('image_too_large');

    final objectPath = '$uid/${const Uuid().v4()}.jpg';
    final bytes = await compressed.readAsBytes();

    await _client.storage.from(_bucket).uploadBinary(
          objectPath,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        );

    return objectPath;
  }

  Future<String?> signedUrlForPath(String? objectPath) async {
    if (objectPath == null || objectPath.trim().isEmpty) return null;
    final urls = await signedUrlsForPaths([objectPath]);
    return urls[objectPath];
  }

  /// Firma en una sola petición y reutiliza las URLs vigentes, así la misma
  /// foto conserva su URL entre recargas del feed.
  Future<Map<String, String>> signedUrlsForPaths(Iterable<String> paths) async {
    final unique = paths.where((p) => p.trim().isNotEmpty).toSet();
    if (unique.isEmpty) return {};

    final now = DateTime.now();
    final result = <String, String>{};
    final missing = <String>[];
    for (final path in unique) {
      final cached = _signedUrlCache[path];
      if (cached != null && cached.expiresAt.isAfter(now.add(_signedUrlReuseMargin))) {
        result[path] = cached.url;
      } else {
        missing.add(path);
      }
    }
    if (missing.isEmpty) return result;

    try {
      final signed = await _client.storage
          .from(_bucket)
          .createSignedUrlsResult(missing, _signedUrlTtl.inSeconds);
      final expiresAt = now.add(_signedUrlTtl);
      for (var i = 0; i < signed.length; i++) {
        final item = signed[i];
        if (item is! SignedUrlSuccess) continue;
        final path = item.path.isNotEmpty ? item.path : missing[i];
        _signedUrlCache[path] = (url: item.signedUrl, expiresAt: expiresAt);
        result[path] = item.signedUrl;
      }
    } catch (_) {
      // Sin URL, la tarjeta se muestra sin foto.
    }
    return result;
  }

  /// Borra fotos propias que no llegaron a publicarse.
  Future<void> removeOwnImages(List<String> paths) async {
    if (paths.isEmpty) return;
    try {
      await _client.storage.from(_bucket).remove(paths);
    } catch (_) {
      // El servidor barre las fotos huérfanas a los 7 días.
    }
  }

  static final _signedUrlCache = <String, ({String url, DateTime expiresAt})>{};
  static const _signedUrlReuseMargin = Duration(hours: 12);
}
