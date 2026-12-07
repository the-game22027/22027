import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Disk caches for remote images loaded by the app.
///
/// `stalePeriod` controls when unused cached files are evicted from disk; freshness and
/// revalidation of active files follow the remote server's HTTP `Cache-Control` / `ETag` headers.
abstract final class MediaCache {
  static CacheManager? _crests;
  static CacheManager? _avatars;

  static const _devLoopbackHosts = {'localhost', '127.0.0.1', '10.0.2.2'};

  /// Team crests and competition emblems: small, stable assets accessed across every match view.
  static CacheManager get crests => _crests ??= CacheManager(
    Config(
      'the_game_crests',
      stalePeriod: const Duration(days: 60),
      maxNrOfCacheObjects: 500,
    ),
  );

  /// Player profile photos (uploaded or from verified sign-in identities).
  static CacheManager get avatars => _avatars ??= CacheManager(
    Config(
      'the_game_avatars',
      stalePeriod: const Duration(days: 14),
      maxNrOfCacheObjects: 300,
    ),
  );

  /// Returns the trimmed URL when it is a valid `https` web URL, otherwise `null`.
  /// In debug builds only, loopback `http` URLs (`localhost`, `127.0.0.1`, `10.0.2.2`) are also
  /// allowed so local-disk media works against the dev server over `adb reverse` (ADR-0041).
  static String? safeHttpsUrl(String? raw, {bool? allowDebugLoopback}) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) return null;
    if (uri.scheme == 'https') return trimmed;
    final allowLocal = allowDebugLoopback ?? kDebugMode;
    if (allowLocal &&
        uri.scheme == 'http' &&
        _devLoopbackHosts.contains(uri.host.toLowerCase())) {
      return trimmed;
    }
    return null;
  }
}
