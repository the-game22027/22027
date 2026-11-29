import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The side menu (artboard `SideMenu`): opens from the avatar of the top bar like X's menu, on a
/// plain dark surface (no world, PO 2026-11-29), with [content] on top. The frame is shared; the
/// content is the app's (`lib/app/shell/side_menu/`), because it reads several features.
class SideMenuFrame extends StatelessWidget {
  const SideMenuFrame({required this.content, super.key});

  final Widget content;

  static const width = 318.0;

  @override
  Widget build(BuildContext context) => Drawer(
    width: width,
    backgroundColor: NightMatchColors.pitchNight,
    shape: const RoundedRectangleBorder(),
    child: Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.large,
        MediaQuery.paddingOf(context).top + MatchSpacing.large,
        MatchSpacing.large,
        28,
      ),
      child: content,
    ),
  );
}
