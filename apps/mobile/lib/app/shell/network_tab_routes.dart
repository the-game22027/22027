import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/widgets/screen_coming_soon.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The Network tab (اكتشف: requests and finding people). A placeholder until the social feature
/// builds the screen from the `Network` artboard (UI overhaul, Neon): it then replaces this list
/// with its own routes in `social_routes.dart`.
final List<RouteBase> networkTabRoutes = [
  GoRoute(
    path: AppRoutes.network,
    builder: (context, state) =>
        ScreenComingSoon(title: AppLocalizations.of(context).commonTabNetwork),
  ),
];
