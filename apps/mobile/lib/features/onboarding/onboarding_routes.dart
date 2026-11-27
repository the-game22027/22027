import 'package:go_router/go_router.dart';

import 'package:the_game/features/onboarding/presentation/views/onboard_battle_screen.dart';
import 'package:the_game/features/onboarding/presentation/views/onboard_league_screen.dart';
import 'package:the_game/features/onboarding/presentation/views/onboard_predict_screen.dart';

/// Paths of the three first-time onboarding screens (`screens-plan.md` §3.2).
abstract final class OnboardingPaths {
  static const battle = '/onboarding';
  static const predict = '/onboarding/predict';
  static const league = '/onboarding/league';
}

/// The first-time screens before sign-in (Carbon's track, screens-plan §3.2).
final List<RouteBase> onboardingRoutes = [
  GoRoute(
    path: OnboardingPaths.battle,
    builder: (context, state) => const OnboardBattleScreen(),
    routes: [
      GoRoute(
        path: 'predict',
        builder: (context, state) => const OnboardPredictScreen(),
      ),
      GoRoute(
        path: 'league',
        builder: (context, state) => const OnboardLeagueScreen(),
      ),
    ],
  ),
];
