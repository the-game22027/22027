import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:the_game/core/storage/media_cache.dart';

/// A player's photo from the disk cache, clipped to a circle of [size]. Without a usable [url]
/// it is just [fallback], so each caller keeps its own initials style; [fallback] also stands in
/// while the photo loads and when it fails.
class AvatarPhoto extends StatelessWidget {
  const AvatarPhoto({
    required this.url,
    required this.size,
    required this.fallback,
    this.cacheManager,
    super.key,
  });

  final String? url;
  final double size;
  final Widget fallback;

  /// Optional override for tests; defaults to [MediaCache.avatars].
  final BaseCacheManager? cacheManager;

  @override
  Widget build(BuildContext context) {
    final safeUrl = MediaCache.safeHttpsUrl(url);
    if (safeUrl == null) return fallback;
    Widget standIn(BuildContext _, Object _, [Object? _]) =>
        Center(child: fallback);
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: safeUrl,
          cacheManager: cacheManager ?? MediaCache.avatars,
          width: size,
          height: size,
          // Width only: giving both sides would stretch a photo that is not square.
          memCacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
              .ceil()
              .clamp(1, 512),
          fit: BoxFit.cover,
          fadeInDuration: Duration.zero,
          fadeOutDuration: Duration.zero,
          placeholder: (context, url) => standIn(context, url),
          errorWidget: standIn,
        ),
      ),
    );
  }
}
