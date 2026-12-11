import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/routing/root_navigator_key.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/home_routes.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_view_model.dart';
import 'package:the_game/features/home/presentation/views/match_details_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../matches_hub_fixtures.dart';

Future<void> _pumpHomeRouter(
  WidgetTester tester,
  FakeMatchesHubRepository repository,
) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.home,
    routes: [
      ...matchesTabRoutes,
      GoRoute(
        path: AppRoutes.play,
        builder: (context, state) => const Scaffold(body: Text('ARENA_SCREEN')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        homeClockProvider.overrideWithValue(() => sampleNowUtc),
        matchesHubRepositoryProvider.overrideWithValue(repository),
      ],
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
}

void main() {
  testWidgets(
    'auto-saves prediction on + tap, filters competitions, and opens arena on empty day',
    (tester) async {
      final repo = buildSampleMatchesHub(isArabic: true);
      await _pumpHomeRouter(tester, repo);

      await tester.scrollUntilVisible(
        find.text('برشلونة'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('زوّد أهداف برشلونة'));
      await tester.pump(predictionSaveDebounce);
      await tester.pump();
      expect(find.text('اتحفظ توقعك'), findsOneWidget);
      expect(repo.submittedPredictions.single, (
        matchId: 'm-open',
        home: 1,
        away: 0,
      ));

      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(find.text('اتحفظ توقعك'), findsNothing);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 1500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('كل الدوريات'));
      await tester.pumpAndSettle();
      final egyptianLeague = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('المصري'),
      );
      // Only the leagues scroll, so on a short screen the row is scrolled into view first.
      await tester.ensureVisible(egyptianLeague);
      await tester.pumpAndSettle();
      await tester.tap(egyptianLeague);
      await tester.pumpAndSettle();
      await tester.tap(find.text('وريني دوري واحد'));
      await tester.pumpAndSettle();
      expect(find.text('بيراميدز'), findsOneWidget);
      expect(find.text('برشلونة'), findsNothing);

      await tester.tap(find.text('25'));
      await tester.pumpAndSettle();
      expect(find.text('مفيش ماتشات اليوم ده'), findsOneWidget);

      await tester.tap(find.text('العب'));
      await tester.pumpAndSettle();
      expect(find.text('ARENA_SCREEN'), findsOneWidget);
    },
  );

  testWidgets(
    'opens a finished match: result, the Man of the Match and your pick',
    (tester) async {
      final repo = buildSampleMatchesHub(isArabic: true);
      await _pumpHomeRouter(tester, repo);

      await tester.scrollUntilVisible(
        find.text('أتلتيكو مدريد'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 150));
      await tester.pumpAndSettle();
      await tester.tap(find.text('أتلتيكو مدريد'));
      await tester.pumpAndSettle();

      expect(find.byType(MatchDetailsScreen), findsOneWidget);
      // The verdict is the server's points, never worked out on the phone.
      expect(find.text('الماتش خلص'), findsOneWidget);
      expect(find.text('النتيجة مظبوطة!'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('رجل الماتش'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('اختيارك: جريزمان · صح'), findsOneWidget);
    },
  );

  testWidgets(
    'picks the Man of the Match from the lineups and saves it with the score',
    (tester) async {
      final repo = buildSampleMatchesHub(isArabic: true);
      final upcoming = repo.detailsBundle!.match.copyWith(
        id: 'm-up',
        status: HubMatchStatus.scheduled,
        score: null,
        isPredictable: true,
        kickoffAt: DateTime.utc(2026, 11, 26, 20),
      );
      repo.detailsBundle = buildUpcomingDetailsBundle(
        upcoming,
        isArabic: true,
        withLineups: true,
      );
      await _pumpHomeRouter(tester, repo);
      GoRouter.of(
        tester.element(find.byType(Scaffold).first),
      ).go(HomePaths.matchDetails('m-up'));
      await tester.pumpAndSettle();

      expect(find.text('مين رجل الماتش؟'), findsOneWidget);
      await tester.ensureVisible(find.text('جريزمان'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('جريزمان'));
      await tester.pump();
      expect(find.text('اختيارك: جريزمان'), findsOneWidget);
      await tester.ensureVisible(find.text('احفظ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('احفظ'));
      await tester.pumpAndSettle();

      expect(repo.submittedPredictions.last, (
        matchId: 'm-up',
        home: 2,
        away: 1,
      ));
      expect(repo.ownPredictions['m-up']?.motmPlayerId, 'h-8');
      expect(find.text('اتحفظ'), findsOneWidget);
    },
  );
}
