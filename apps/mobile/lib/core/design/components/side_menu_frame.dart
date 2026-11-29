import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/world_art.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/match_spacing.dart';

/// The side menu (artboard `SideMenu`): opens from the avatar of the top bar like X's menu, on
/// the locker room world, with [content] on top. The frame is shared; the content is the app's
/// (`lib/app/shell/side_menu/`), because it reads several features.
class SideMenuFrame extends StatelessWidget {
  const SideMenuFrame({required this.content, super.key});

  final Widget content;

  static const width = 318.0;

  @override
  Widget build(BuildContext context) => Drawer(
    width: width,
    backgroundColor: WorldArts.locker.baseColor,
    shape: const RoundedRectangleBorder(),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const WorldArt(WorldArts.locker),
        // The canvas darkens the world towards the bottom so the list reads on it.
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.4, 0.7],
                colors: [
                  WorldArts.locker.baseColor.withValues(alpha: 0.15),
                  WorldArts.locker.baseColor.withValues(alpha: 0.55),
                  WorldArts.locker.baseColor.withValues(alpha: 0.92),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MatchSpacing.large,
            84,
            MatchSpacing.large,
            28,
          ),
          child: content,
        ),
      ],
    ),
  );
}
