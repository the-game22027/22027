import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/widgets/screen_coming_soon.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The ranking tab (Carbon's track, screens-plan §3.2).
final List<RouteBase> rankingTabRoutes = [
  GoRoute(
    path: AppRoutes.ranking,
    builder: (context, state) =>
        ScreenComingSoon(title: AppLocalizations.of(context).commonTabRanking),
  ),
];
