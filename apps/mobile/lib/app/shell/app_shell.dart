import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/shell/side_menu/side_menu_content.dart';
import 'package:the_game/app/shell/swipe_to_open_menu.dart';
import 'package:the_game/core/design/components/app_top_bar.dart';
import 'package:the_game/core/design/components/match_nav_bar.dart';
import 'package:the_game/core/design/components/side_menu_frame.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/navigation/nav_dock_compact.dart';
import 'package:the_game/core/navigation/nav_dock_scroll_tracker.dart';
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
class AppShell extends ConsumerStatefulWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  /// The branch order of the router: matches, ranking, squad, network.
  static const tabs = AppTab.values;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();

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

class _AppShellState extends ConsumerState<AppShell> {
  final _scrollTracker = NavDockScrollTracker();

  StatefulNavigationShell get navigationShell => widget.navigationShell;
  static const tabs = AppShell.tabs;

  /// The page on screen scrolls: its direction shrinks or restores the nav bar. A scroller inside
  /// a page (a row that scrolls sideways) does not count.
  bool _followScroll(ScrollNotification notification) {
    if (notification is! ScrollUpdateNotification ||
        notification.metrics.axis != Axis.vertical ||
        notification.depth > 1) {
      return false;
    }
    final isCompact = _scrollTracker.follow(
      pixels: notification.metrics.pixels,
      delta: notification.scrollDelta ?? 0,
    );
    ref.read(navDockCompactProvider.notifier).change(isCompact: isCompact);
    return false;
  }

  void _showFullNavBar() {
    _scrollTracker.reset();
    ref.read(navDockCompactProvider.notifier).change(isCompact: false);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileViewModelProvider).value;
    final isNavBarCompact = ref.watch(navDockCompactProvider);
    final media = MediaQuery.of(context);
    // Measured out here, not inside the scaffold: with `extendBody` the scaffold already adds the
    // nav bar's height to its body's bottom padding, and it would be counted twice.
    final navBarCovered = MatchNavBar.coveredHeightOf(context);
    // Back from any other tab's first page returns to the first tab; only the first tab leaves
    // the app. A page pushed inside a tab pops first, because the tab's own navigator handles
    // back before this scope sees it.
    return PopScope(
      canPop: navigationShell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _showFullNavBar();
        navigationShell.goBranch(0);
      },
      child: Scaffold(
        // Each tab's WorldScaffold handles keyboard insets itself while keeping its world
        // stationary; letting the shell resize too would squish the world and double-inset tabs.
        resizeToAvoidBottomInset: false,
        extendBody: true,
        extendBodyBehindAppBar: true,
        endDrawer: const SideMenuFrame(content: SideMenuContent()),
        // A swipe from the end edge opens the menu, as the avatar does. The default strip is 20 px,
        // which a thumb rarely hits; 56 px is a real edge, past the phone's own back gesture.
        endDrawerEnableOpenDragGesture: true,
        drawerEdgeDragWidth: 56,
        body: Builder(
          builder: (context) => Stack(
            children: [
              MediaQuery(
                data: media.copyWith(
                  // The tabs start under the top bar and end above the floating nav bar (or the
                  // keyboard once it rises above the nav bar, matching MediaQuery.padding rules).
                  padding: media.padding.copyWith(
                    top: AppTopBar.heightOf(context),
                    bottom: math.max(
                      0,
                      navBarCovered - media.viewInsets.bottom,
                    ),
                  ),
                ),
                child: SwipeToOpenMenu(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _followScroll,
                    child: RoomLinkOutcomeListener(
                      child: RoomInviteBannerHost(child: navigationShell),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                child: AppTopBar(
                  initials: AppShell._initialsOf(profile?.displayName),
                  avatarUrl: profile?.avatarUrl,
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
          isCompact: isNavBarCompact,
          onTabSelected: (tab) {
            final index = tabs.indexOf(tab);
            if (index != navigationShell.currentIndex) _showFullNavBar();
            // A second tap on the current tab goes back to its root.
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          onPlayPressed: () => context.push(AppRoutes.play),
        ),
      ),
    );
  }
}
