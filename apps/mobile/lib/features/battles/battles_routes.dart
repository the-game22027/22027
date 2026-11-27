import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/widgets/screen_coming_soon.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The arena, full screen over the tabs (the orchestrator's track, screens-plan §3.1).
final List<RouteBase> battlesRoutes = [
  GoRoute(
    path: AppRoutes.play,
    builder: (context, state) =>
        ScreenComingSoon(title: AppLocalizations.of(context).commonTabPlay),
  ),
  // A room link: the router's redirect kept the code; signed-out players went to sign-in first.
  GoRoute(
    path: AppRoutes.roomLink,
    redirect: (context, state) => AppRoutes.home,
  ),
];
