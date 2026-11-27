import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/splash/presentation/views/splash_screen.dart';

/// The splash while the session restores (Carbon's track, screens-plan §3.2).
final List<RouteBase> splashRoutes = [
  GoRoute(
    path: AppRoutes.splash,
    builder: (context, state) => const SplashScreen(),
  ),
];
