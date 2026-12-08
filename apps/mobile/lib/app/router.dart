import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/app/settings_route.dart';
import 'package:the_game/app/shell/app_shell.dart';
import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/core/models/stored_session.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/routing/root_navigator_key.dart';
import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/account/account_routes.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_guide_dialog.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_link.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/room_link_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/views/play_with_friend.dart';
import 'package:the_game/features/home/home_routes.dart';
import 'package:the_game/features/leaderboards/leaderboards_routes.dart';
import 'package:the_game/features/onboarding/onboarding_routes.dart';
import 'package:the_game/features/server_status/server_status_routes.dart';
import 'package:the_game/features/social/social_routes.dart';
import 'package:the_game/features/splash/splash_routes.dart';

/// Screens anyone can open, signed in or not.
const _publicRoutes = {AppRoutes.serverStatus, AppRoutes.settings};

/// The redirect guard, kept pure so it can be tested without widgets.
/// Returns where to go instead of [location], or null to stay.
String? findRedirectForSession({
  required AsyncValue<StoredSession?> session,
  required String location,
  required bool isDevFlavor,
}) {
  if (_publicRoutes.contains(location)) return null;

  final isOnSignInScreen =
      location == AppRoutes.signIn ||
      location == passwordSignInRoute ||
      location == passwordRegisterRoute ||
      (isDevFlavor && location == AppRoutes.devSignIn);

  return switch (session) {
    AsyncData(value: null) ||
    AsyncError() => isOnSignInScreen ? null : AppRoutes.signIn,
    AsyncData(value: final signedIn?) when signedIn.needsProfileSetup =>
      location == playerCardSetupRoute ? null : playerCardSetupRoute,
    // A new password account goes on to the player card for its name and team (optional).
    AsyncData() when location == passwordRegisterRoute => playerCardSetupRoute,
    AsyncData() =>
      isOnSignInScreen || location == AppRoutes.splash ? AppRoutes.home : null,
    _ => location == AppRoutes.splash ? null : AppRoutes.splash,
  };
}

final routerProvider = Provider<GoRouter>((ref) {
  final config = ref.watch(appConfigProvider);

  // go_router asks for a Listenable; this one fires on every session change so the guard
  // runs again (for example after sign-in, sign-out or a 401).
  final sessionChanges = ValueNotifier<AsyncValue<StoredSession?>>(
    ref.read(sessionControllerProvider),
  );
  ref
    ..listen(
      sessionControllerProvider,
      (_, next) => sessionChanges.value = next,
    )
    ..onDispose(sessionChanges.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: sessionChanges,
    redirect: (context, state) {
      final roomCode = findRoomCodeInLink(state.uri);
      if (roomCode != null) {
        // After this navigation, not during it: providers must not change mid-build.
        unawaited(
          Future.microtask(
            () => ref
                .read(roomLinkViewModelProvider.notifier)
                .rememberRoomCode(roomCode),
          ),
        );
      }
      return findRedirectForSession(
        session: sessionChanges.value,
        location: state.matchedLocation,
        isDevFlavor: config.isDevFlavor,
      );
    },
    // Each feature owns its routes file (screens-plan §4); this list only puts them together.
    routes: [
      ...splashRoutes,
      ...onboardingRoutes,
      ...buildAccountRoutes(isDevFlavor: config.isDevFlavor),
      ...serverStatusRoutes,
      ...settingsRoutes,
      ...battlesRoutes,
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: matchesTabRoutes),
          StatefulShellBranch(routes: rankingTabRoutes),
          StatefulShellBranch(
            routes: buildSquadTabRoutes(
              playWithFriend: playWithFriend,
              openSquadGame: (context, gameType, inviteUserIds) => context.push(
                PlayPaths.gameSetup(gameType),
                extra: inviteUserIds,
              ),
              showSquadGameGuide: showGameGuideDialog,
              createSquadRoom: (context, inviteUserIds) =>
                  context.push(PlayPaths.newRoom, extra: inviteUserIds),
              joinRoomByCode: (context) => context.push(PlayPaths.joinWithCode),
            ),
          ),
          StatefulShellBranch(
            routes: buildNetworkTabRoutes(playWithFriend: playWithFriend),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
