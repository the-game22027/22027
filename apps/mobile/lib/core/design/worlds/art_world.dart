import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/icons/world_art.dart';
import 'package:the_game/core/design/icons/world_arts.dart';

/// A world drawn from the canvas art: its base colour with the scenery on top. For the `world` of
/// a `WorldScaffold`.
class ArtWorld extends StatelessWidget {
  const ArtWorld(this.art, {super.key});

  final WorldArts art;

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: art.baseColor, child: WorldArt(art));
}
