import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/icons/world_art.dart';
import 'package:the_game/core/design/icons/world_arts.dart';

/// A world drawn from the canvas art, kept quiet so it never competes with the content: the
/// scenery is faded into its base colour and darkened further towards the bottom (PO, 2026-11-29:
/// the art must not read as a picture or as form fields under the cards). For the `world` of a
/// `WorldScaffold`.
class ArtWorld extends StatelessWidget {
  const ArtWorld(this.art, {this.presence = 0.3, super.key});

  final WorldArts art;

  /// How much of the scenery shows, 0 to 1.
  final double presence;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: art.baseColor,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Opacity(opacity: presence, child: WorldArt(art)),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                art.baseColor.withValues(alpha: 0),
                art.baseColor.withValues(alpha: 0.85),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
