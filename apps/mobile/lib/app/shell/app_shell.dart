import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/match_nav_bar.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_invite_banner_host.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_link_outcome_listener.dart';

/// The four tabs under one bottom bar. Each tab keeps its own stack (go_router's stateful shell),
/// so switching tabs never loses a player's place; the center button opens the arena over them.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  /// The branch order of the router: matches, ranking, squad, account.
  static const tabs = AppTab.values;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: RoomLinkOutcomeListener(
      child: RoomInviteBannerHost(child: navigationShell),
    ),
    extendBody: true,
    bottomNavigationBar: MatchNavBar(
      currentTab: tabs[navigationShell.currentIndex],
      onTabSelected: (tab) {
        final index = tabs.indexOf(tab);
        // A second tap on the current tab goes back to its root.
        navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        );
      },
      onPlayPressed: () => context.push(AppRoutes.play),
    ),
  );
}
