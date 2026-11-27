import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/leaderboards/presentation/views/leaderboard_screen.dart';

/// The ranking tab (Carbon's track, screens-plan §3.2).
final List<RouteBase> rankingTabRoutes = [
  GoRoute(
    path: AppRoutes.ranking,
    builder: (context, state) => const LeaderboardScreen(),
  ),
];
