import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/storage/media_cache.dart';

/// A team crest or league emblem from the server's image URL, on a round disc. The short [code]
/// shows while the image loads, when there is no URL, and when the image fails, so a slow or
/// missing logo never leaves a hole.
class NetworkCrest extends StatelessWidget {
  const NetworkCrest({
    required this.code,
    required this.imageUrl,
    required this.size,
    this.codeColor = NightMatchColors.muted,
    this.codeStyle,
    this.cacheManager,
    super.key,
  });

  final String code;
  final String? imageUrl;
  final double size;
  final Color codeColor;

  /// Replaces the default code style, for a caller whose fallback disc already had its own look.
  final TextStyle? codeStyle;

  /// Optional override for tests; defaults to [MediaCache.crests].
  final BaseCacheManager? cacheManager;

  @override
  Widget build(BuildContext context) {
    final url = MediaCache.safeHttpsUrl(imageUrl);
    final fallback = _buildCodeDisc(context);
    if (url == null) return fallback;

    final imageSize = size * 0.72;
    final cachePx = (imageSize * MediaQuery.devicePixelRatioOf(context))
        .ceil()
        .clamp(1, 512);
    final image = _isSvgUrl(url)
        ? SvgPicture.network(
            url,
            width: imageSize,
            height: imageSize,
            placeholderBuilder: (_) => fallback,
            errorBuilder: (_, _, _) => fallback,
          )
        : CachedNetworkImage(
            imageUrl: url,
            cacheManager: cacheManager ?? MediaCache.crests,
            width: imageSize,
            height: imageSize,
            // Width only: giving both sides would stretch a crest that is not square.
            memCacheWidth: cachePx,
            fit: BoxFit.contain,
            fadeInDuration: Duration.zero,
            fadeOutDuration: Duration.zero,
            placeholder: (_, _) => fallback,
            errorWidget: (_, _, _) => fallback,
          );
    return Semantics(
      label: code,
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: Center(child: image),
      ),
    );
  }

  Widget _buildCodeDisc(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      color: NightMatchColors.raisedHigh,
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: Text(
      code.length > 3 ? code.substring(0, 3) : code,
      maxLines: 1,
      overflow: TextOverflow.clip,
      style:
          codeStyle ??
          context.matchText.digits.copyWith(
            fontSize: size <= 26 ? 9.5 : (size <= 32 ? 11 : 13),
            fontWeight: FontWeight.w600,
            color: codeColor,
          ),
    ),
  );

  static bool _isSvgUrl(String url) =>
      Uri.tryParse(url)?.path.toLowerCase().endsWith('.svg') ?? false;
}
