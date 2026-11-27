import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/widgets/screen_coming_soon.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The squad tab (Neon's track, screens-plan §3.3): its root and every screen pushed in it.
final List<RouteBase> squadTabRoutes = [
  GoRoute(
    path: AppRoutes.squad,
    builder: (context, state) =>
        ScreenComingSoon(title: AppLocalizations.of(context).commonTabSquad),
  ),
];
