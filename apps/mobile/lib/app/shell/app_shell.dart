import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/shell/side_menu/side_menu_content.dart';
import 'package:the_game/core/design/components/app_top_bar.dart';
import 'package:the_game/core/design/components/match_nav_bar.dart';
import 'package:the_game/core/design/components/side_menu_frame.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/account/presentation/view_models/profile_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_invite_banner_host.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_link_outcome_listener.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The four tabs under one fixed top bar and one floating bottom bar. Each tab keeps its own
/// stack (go_router's stateful shell), so switching tabs never loses a player's place; the
/// center button opens the arena over them, and the avatar opens the side menu.
///
/// The tabs' worlds fill the whole screen; their content starts under the top bar and ends above
/// the nav bar because the shell sets the paddings they read from `MediaQuery`.
class AppShell extends ConsumerWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  /// The branch order of the router: matches, ranking, squad, network.
  static const tabs = AppTab.values;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileViewModelProvider).value;
    final media = MediaQuery.of(context);
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      endDrawer: const SideMenuFrame(content: SideMenuContent()),
      body: Builder(
        builder: (context) => Stack(
          children: [
            MediaQuery(
              data: media.copyWith(
                // The tabs start under the top bar and end above the floating nav bar.
                padding: media.padding.copyWith(
                  top: AppTopBar.heightOf(context),
                  bottom: MatchNavBar.coveredHeightOf(context),
                ),
              ),
              child: RoomLinkOutcomeListener(
                child: RoomInviteBannerHost(child: navigationShell),
              ),
            ),
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: AppTopBar(
                initials: _initialsOf(profile?.displayName),
                onAvatarPressed: () => Scaffold.of(context).openEndDrawer(),
                // Placeholder until the notifications work (PO, 2026-11-30).
                onNotificationsPressed: () => TopNotice.show(
                  context,
                  AppLocalizations.of(context).notificationsSoon,
                ),
              ),
            ),
          ],
        ),
      ),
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

  /// The first letters of the first two words of the name, or an ellipsis while it loads.
  static String _initialsOf(String? displayName) {
    final words = (displayName ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2);
    if (words.isEmpty) return '…';
    return words.map((word) => String.fromCharCode(word.runes.first)).join(' ');
  }
}
