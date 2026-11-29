import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// What the side menu shows under its world. The account feature overrides it with the player
/// card and the full list (artboard `SideMenu`); until then the default has the three
/// destinations that already exist.
final sideMenuContentProvider = Provider<WidgetBuilder>(
  (ref) =>
      (context) => const DefaultSideMenuItems(),
);

/// The side menu (artboard `SideMenu`): opens from the avatar of the top bar like X's menu, on
/// its own world, with [content] on top. The frame is shared; the content is the account's.
class SideMenuFrame extends ConsumerWidget {
  const SideMenuFrame({super.key});

  static const width = 318.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(sideMenuContentProvider);
    return Drawer(
      width: width,
      backgroundColor: NightMatchColors.studioNight,
      shape: const RoundedRectangleBorder(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ExcludeSemantics(
            child: PitchWorld(presence: WorldPresence.faint),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.large + 2,
              84,
              MatchSpacing.large + 2,
              MatchSpacing.bottomSafeGap,
            ),
            child: content(context),
          ),
        ],
      ),
    );
  }
}

/// The destinations that exist today, as a plain list.
class DefaultSideMenuItems extends StatelessWidget {
  const DefaultSideMenuItems({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget item(String label, IconData icon, String route) => ListTile(
      minTileHeight: 52,
      leading: Icon(icon, color: NightMatchColors.ink),
      title: Text(label, style: context.matchText.body.copyWith(fontSize: 17)),
      onTap: () {
        Navigator.of(context).maybePop();
        context.push(route);
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        item(l10n.sideMenuAccount, Icons.person_outline, AppRoutes.account),
        item(
          l10n.sideMenuSettings,
          Icons.settings_outlined,
          AppRoutes.settings,
        ),
        item(
          l10n.sideMenuDevices,
          Icons.smartphone_outlined,
          AppRoutes.accountSessions,
        ),
      ],
    );
  }
}
