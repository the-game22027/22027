import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/onboarding/domain/models/onboarding_models.dart';
import 'package:the_game/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:the_game/features/onboarding/onboarding_providers.dart';
import 'package:the_game/features/onboarding/onboarding_routes.dart';
import 'package:the_game/features/onboarding/presentation/view_models/onboarding_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

class _FakeOnboardingRepository implements OnboardingRepository {
  bool completed = false;

  @override
  bool hasCompletedOnboarding() => completed;

  @override
  Future<void> markOnboardingCompleted() async {
    completed = true;
  }
}

class _PresetOnboardingViewModel extends OnboardingViewModel {
  _PresetOnboardingViewModel(this.initial);

  final OnboardingState initial;

  @override
  OnboardingState build() => initial;
}

Future<void> _pumpOnboardingScreen(
  WidgetTester tester, {
  required String location,
  Locale locale = const Locale('ar'),
  OnboardingState initialState = const OnboardingState(),
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: location,
    routes: [
      ...onboardingRoutes,
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SizedBox.shrink(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingRepositoryProvider.overrideWithValue(
          _FakeOnboardingRepository(),
        ),
        onboardingViewModelProvider.overrideWith(
          () => _PresetOnboardingViewModel(initialState),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildNightMatchTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('OnboardBattle states match artboard in Arabic and English', (
    tester,
  ) async {
    for (final (locale, suffix) in [
      (const Locale('ar'), 'ar'),
      (const Locale('en'), 'en'),
    ]) {
      await _pumpOnboardingScreen(
        tester,
        location: OnboardingPaths.battle,
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/onboard_battle_idle_$suffix.png'),
      );

      await _pumpOnboardingScreen(
        tester,
        location: OnboardingPaths.battle,
        locale: locale,
        initialState: const OnboardingState(
          verdict: OnboardingAnswerVerdict.right,
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/onboard_battle_right_$suffix.png'),
      );

      await _pumpOnboardingScreen(
        tester,
        location: OnboardingPaths.battle,
        locale: locale,
        initialState: OnboardingState(
          answerText: suffix == 'ar' ? 'زيدان' : 'Zidane',
          verdict: OnboardingAnswerVerdict.wrong,
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/onboard_battle_wrong_$suffix.png'),
      );
    }
  });

  testWidgets('OnboardPredict states match artboard in Arabic and English', (
    tester,
  ) async {
    for (final (locale, suffix) in [
      (const Locale('ar'), 'ar'),
      (const Locale('en'), 'en'),
    ]) {
      await _pumpOnboardingScreen(
        tester,
        location: OnboardingPaths.predict,
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/onboard_predict_open_$suffix.png'),
      );

      await _pumpOnboardingScreen(
        tester,
        location: OnboardingPaths.predict,
        locale: locale,
        initialState: const OnboardingState(homeGoals: 2, awayGoals: 1),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/onboard_predict_saved_$suffix.png'),
      );
    }
  });

  testWidgets('OnboardLeague states match artboard in Arabic and English', (
    tester,
  ) async {
    for (final (locale, suffix) in [
      (const Locale('ar'), 'ar'),
      (const Locale('en'), 'en'),
    ]) {
      await _pumpOnboardingScreen(
        tester,
        location: OnboardingPaths.league,
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/onboard_league_month_$suffix.png'),
      );
    }
    await _pumpOnboardingScreen(
      tester,
      location: OnboardingPaths.league,
      initialState: const OnboardingState(
        selectedPeriod: OnboardingDemoPeriod.week,
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/onboard_league_week_ar.png'),
    );
  });
}
