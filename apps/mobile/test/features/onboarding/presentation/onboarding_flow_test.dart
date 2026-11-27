import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:the_game/features/onboarding/onboarding_providers.dart';
import 'package:the_game/features/onboarding/onboarding_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

class _RecordingOnboardingRepository implements OnboardingRepository {
  bool completed = false;

  @override
  bool hasCompletedOnboarding() => completed;

  @override
  Future<void> markOnboardingCompleted() async {
    completed = true;
  }
}

Future<(GoRouter, _RecordingOnboardingRepository)> _pumpFlow(
  WidgetTester tester, {
  String initialLocation = OnboardingPaths.battle,
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final repository = _RecordingOnboardingRepository();
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      ...onboardingRoutes,
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const Scaffold(body: Text('SIGN_IN')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [onboardingRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildNightMatchTheme(),
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (router, repository);
}

void main() {
  testWidgets(
    'walks through all three interactive screens and finishes to sign-in',
    (tester) async {
      final (router, repository) = await _pumpFlow(tester);

      // Step 1: submit default Seedorf answer -> right verdict, then wrong answer -> wrong.
      await tester.tap(find.byKey(const Key('onboarding-answer-submit')));
      await tester.pumpAndSettle();
      expect(
        find.text('صح! كلارنس سيدورف: أياكس، ريال مدريد، وميلان.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('onboarding-answer-input')),
        'زيدان',
      );
      await tester.pumpAndSettle();
      expect(find.text('جرّب: ابعت الإجابة'), findsOneWidget);

      await tester.tap(find.byKey(const Key('onboarding-answer-submit')));
      await tester.pumpAndSettle();
      expect(find.textContaining('غلط.. جرّب تاني'), findsOneWidget);

      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, OnboardingPaths.predict);

      // Step 2: tap first '+' -> predicts 1-0 and updates hint pill.
      await tester.tap(find.text('+').first);
      await tester.pumpAndSettle();
      expect(find.text('اتحفظ'), findsOneWidget);
      expect(find.text('اتحفظ.. ومستخبي عن صحابك لحد البداية'), findsOneWidget);

      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, OnboardingPaths.league);

      // Step 3: switch period tab to 'الأسبوع' -> updates points, then 'يلا نبدأ' -> sign-in.
      await tester.tap(find.text('الأسبوع'));
      await tester.pumpAndSettle();
      expect(find.text('48'), findsOneWidget);

      await tester.tap(find.text('يلا نبدأ'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.signIn);
      expect(repository.completed, isTrue);
    },
  );

  testWidgets('skip marks onboarding completed and goes to sign-in', (
    tester,
  ) async {
    final (router, repository) = await _pumpFlow(tester);

    await tester.tap(find.byKey(const Key('onboarding-skip')));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.signIn);
    expect(repository.completed, isTrue);
  });
}
