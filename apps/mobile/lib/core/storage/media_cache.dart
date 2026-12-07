import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Disk caches for remote images loaded by the app.
///
/// `stalePeriod` controls when unused cached files are evicted from disk; freshness and
/// revalidation of active files follow the remote server's HTTP `Cache-Control` / `ETag` headers.
abstract final class MediaCache {
  static CacheManager? _crests;
  static CacheManager? _avatars;

  /// Team crests and competition emblems: small, stable assets accessed across every match view.
  static CacheManager get crests => _crests ??= CacheManager(
    Config(
      'the_game_crests',
      stalePeriod: const Duration(days: 60),
      maxNrOfCacheObjects: 500,
    ),
  );

  /// Player profile photos (from verified sign-in identities).
  static CacheManager get avatars => _avatars ??= CacheManager(
    Config(
      'the_game_avatars',
      stalePeriod: const Duration(days: 14),
      maxNrOfCacheObjects: 300,
    ),
  );

  /// Returns the trimmed URL when it is a valid `https` web URL, otherwise `null`.
  static String? safeHttpsUrl(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return trimmed;
  }
}
