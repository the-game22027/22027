import 'package:go_router/go_router.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/widgets/screen_coming_soon.dart';
import 'package:the_game/features/battles/arena/presentation/views/battle_host_screen.dart';
import 'package:the_game/features/battles/arena/presentation/views/game_guide_screen.dart';
import 'package:the_game/features/battles/arena/presentation/views/play_home_screen.dart';
import 'package:the_game/features/battles/arena/presentation/views/searching_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The arena's paths, under `/play` (full screen over the tabs).
abstract final class PlayPaths {
  static String gameGuide(GameType gameType) =>
      '${AppRoutes.play}/games/${convertGameTypeToCode(gameType)}';
  static const searching = '${AppRoutes.play}/searching';

  /// The live battle: match found, segment intros, the game, the end (one host screen).
  static const battle = '${AppRoutes.play}/battle';
  static const newRoom = '${AppRoutes.play}/rooms/new';
  static const joinWithCode = '${AppRoutes.play}/join';
}

/// The arena, full screen over the tabs (the orchestrator's track, screens-plan §3.1).
final List<RouteBase> battlesRoutes = [
  GoRoute(
    path: AppRoutes.play,
    builder: (context, state) => const PlayHomeScreen(),
    routes: [
      GoRoute(
        path: 'games/:gameType',
        builder: (context, state) => GameGuideScreen(
          gameType: findGameTypeByCode(state.pathParameters['gameType'] ?? ''),
        ),
      ),
      GoRoute(
        path: 'searching',
        builder: (context, state) => const SearchingScreen(),
      ),
      GoRoute(
        path: 'battle',
        builder: (context, state) => const BattleHostScreen(),
      ),
      // The room screens (screens-plan §3.1) replace these next.
      for (final path in ['rooms/new', 'join'])
        GoRoute(
          path: path,
          builder: (context, state) => ScreenComingSoon(
            title: AppLocalizations.of(context).commonTabPlay,
          ),
        ),
    ],
  ),
  // A room link: the router's redirect kept the code; signed-out players went to sign-in first.
  GoRoute(
    path: AppRoutes.roomLink,
    redirect: (context, state) => AppRoutes.home,
  ),
];
