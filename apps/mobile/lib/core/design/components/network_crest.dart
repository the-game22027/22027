import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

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
    super.key,
  });

  final String code;
  final String? imageUrl;
  final double size;
  final Color codeColor;

  /// Replaces the default code style, for a caller whose fallback disc already had its own look.
  final TextStyle? codeStyle;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    final fallback = _buildCodeDisc(context);
    if (url == null || url.isEmpty) return fallback;

    final imageSize = size * 0.72;
    final image = _isSvgUrl(url)
        ? SvgPicture.network(
            url,
            width: imageSize,
            height: imageSize,
            placeholderBuilder: (_) => fallback,
            errorBuilder: (_, _, _) => fallback,
          )
        : Image.network(
            url,
            width: imageSize,
            height: imageSize,
            fit: BoxFit.contain,
            frameBuilder: (_, child, frame, wasSynchronouslyLoaded) =>
                frame == null && !wasSynchronouslyLoaded ? fallback : child,
            errorBuilder: (_, _, _) => fallback,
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
