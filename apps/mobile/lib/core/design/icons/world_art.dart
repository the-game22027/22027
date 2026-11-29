import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:the_game/core/design/icons/world_art_cache.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// The scenery of one game world, filling the space it is given. It is transparent: put the
/// world's base colour and its glows behind it and its tint above it.
///
/// The artboard is 390 × 844. The art is scaled to cover the space and pinned to the top, so the
/// floodlight band and the pitch lines always show and a short phone loses only the faded bottom.
/// With the world in [WorldArtCache] it paints on the first frame; without, it loads and appears
/// a moment later.
class WorldArt extends StatelessWidget {
  const WorldArt(this.art, {super.key});

  final WorldArts art;

  @override
  Widget build(BuildContext context) {
    final cached = WorldArtCache.pictureOf(art);
    return ExcludeSemantics(
      child: SizedBox.expand(
        child: cached != null
            ? CustomPaint(painter: _CoverTopPainter(cached))
            : VectorGraphic(
                loader: AssetBytesLoader(art.assetPath),
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
      ),
    );
  }
}

class _CoverTopPainter extends CustomPainter {
  const _CoverTopPainter(this.info);

  final PictureInfo info;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.max(
      size.width / info.size.width,
      size.height / info.size.height,
    );
    final left = (size.width - info.size.width * scale) / 2;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(left, 0)
      ..scale(scale)
      ..drawPicture(info.picture)
      ..restore();
  }

  @override
  bool shouldRepaint(_CoverTopPainter oldDelegate) => oldDelegate.info != info;
}
