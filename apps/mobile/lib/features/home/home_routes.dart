import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/routing/root_navigator_key.dart';
import 'package:the_game/features/home/presentation/views/home_screen.dart';
import 'package:the_game/features/home/presentation/views/match_details_screen.dart';

/// Paths inside the Matches tab (`AppRoutes.home`).
abstract final class HomePaths {
  static String matchDetails(String matchId) =>
      '${AppRoutes.home}/matches/$matchId';
}

/// The matches tab (Carbon's track, screens-plan §3.2): its root and every screen pushed in it.
final List<RouteBase> matchesTabRoutes = [
  GoRoute(
    path: AppRoutes.home,
    builder: (context, state) => const HomeScreen(),
    routes: [
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: 'matches/:matchId',
        builder: (context, state) =>
            MatchDetailsScreen(matchId: state.pathParameters['matchId']!),
      ),
    ],
  ),
];
