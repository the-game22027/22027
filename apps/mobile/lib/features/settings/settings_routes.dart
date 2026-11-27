import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/settings/presentation/views/settings_screen.dart';

/// Settings (Neon's track, screens-plan §3.3); open to signed-out players too.
final List<RouteBase> settingsRoutes = [
  GoRoute(
    path: AppRoutes.settings,
    builder: (context, state) => const SettingsScreen(),
  ),
];
