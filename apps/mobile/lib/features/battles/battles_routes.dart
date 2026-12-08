import 'package:go_router/go_router.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/arena/presentation/views/battle_host_screen.dart';
import 'package:the_game/features/battles/arena/presentation/views/play_home_screen.dart';
import 'package:the_game/features/battles/arena/presentation/views/searching_screen.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_join_refusal.dart';
import 'package:the_game/features/battles/lobby/presentation/views/game_setup_screen.dart';
import 'package:the_game/features/battles/lobby/presentation/views/join_code_screen.dart';
import 'package:the_game/features/battles/lobby/presentation/views/room_link_failed_screen.dart';
import 'package:the_game/features/battles/lobby/presentation/views/room_lobby_screen.dart';
import 'package:the_game/features/battles/lobby/presentation/views/room_setup_screen.dart';

/// The arena's paths, under `/play` (full screen over the tabs).
abstract final class PlayPaths {
  /// Customize a game before playing it: rounds, topics and level, then a room (ADR-0032).
  static String gameSetup(GameType gameType) =>
      '${AppRoutes.play}/games/${convertGameTypeToCode(gameType)}';
  static const searching = '${AppRoutes.play}/searching';

  /// One game's own queue, with a bot after a few seconds: the development demo of a game.
  static String searchingFor(GameType gameType) =>
      '$searching?game=${convertGameTypeToCode(gameType)}';

  /// The live battle: match found, segment intros, the game, the end (one host screen).
  static const battle = '${AppRoutes.play}/battle';
  static const newRoom = '${AppRoutes.play}/rooms/new';
  static const joinWithCode = '${AppRoutes.play}/join';

  /// The room the player is in (the lobby), from the battle session.
  static const lobby = '${AppRoutes.play}/room';
  static const editRoom = '${AppRoutes.play}/room/edit';
  static String linkFailed(RoomJoinRefusal refusal) =>
      '${AppRoutes.play}/link-failed/${refusal.name}';
}

/// The arena, full screen over the tabs (the orchestrator's track, screens-plan §3.1).
final List<RouteBase> battlesRoutes = [
  GoRoute(
    path: AppRoutes.play,
    builder: (context, state) => const PlayHomeScreen(),
    routes: [
      GoRoute(
        path: 'games/:gameType',
        builder: (context, state) => GameSetupScreen(
          gameType: findGameTypeByCode(state.pathParameters['gameType'] ?? ''),
          initialInviteUserIds: _extractInviteUserIds(state.extra),
        ),
      ),
      GoRoute(
        path: 'searching',
        builder: (context, state) {
          final code = state.uri.queryParameters['game'];
          return SearchingScreen(
            gameType: code == null ? null : findGameTypeByCode(code),
          );
        },
      ),
      GoRoute(
        path: 'battle',
        builder: (context, state) => const BattleHostScreen(),
      ),
      GoRoute(
        path: 'join',
        builder: (context, state) => const JoinCodeScreen(),
      ),
      GoRoute(
        path: 'link-failed/:reason',
        builder: (context, state) => RoomLinkFailedScreen(
          refusal: RoomJoinRefusal.values.byName(
            state.pathParameters['reason'] ?? RoomJoinRefusal.notFound.name,
          ),
        ),
      ),
      GoRoute(
        path: 'room',
        builder: (context, state) => const RoomLobbyScreen(),
      ),
      GoRoute(
        path: 'rooms/new',
        builder: (context, state) => RoomSetupScreen(
          isEditing: false,
          initialInviteUserIds: _extractInviteUserIds(state.extra),
        ),
      ),
      GoRoute(
        path: 'room/edit',
        builder: (context, state) => const RoomSetupScreen(isEditing: true),
      ),
    ],
  ),
  // A room link: the router's redirect kept the code; signed-out players went to sign-in first.
  GoRoute(
    path: AppRoutes.roomLink,
    redirect: (context, state) => AppRoutes.home,
  ),
];

List<String> _extractInviteUserIds(Object? extra) =>
    extra is List<String> ? extra : const [];
