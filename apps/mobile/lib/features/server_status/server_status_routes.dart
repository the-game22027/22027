import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/server_status/presentation/views/server_status_screen.dart';

/// Server status (Neon's track, screens-plan §3.3); open to signed-out players too.
final List<RouteBase> serverStatusRoutes = [
  GoRoute(
    path: AppRoutes.serverStatus,
    builder: (context, state) => const ServerStatusScreen(),
  ),
];
