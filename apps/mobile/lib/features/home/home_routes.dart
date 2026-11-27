import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/home/presentation/views/home_screen.dart';

/// The matches tab (Carbon's track, screens-plan §3.2): its root and every screen pushed in it.
final List<RouteBase> matchesTabRoutes = [
  GoRoute(
    path: AppRoutes.home,
    builder: (context, state) => const HomeScreen(),
  ),
];
