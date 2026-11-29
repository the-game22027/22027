import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/routing/root_navigator_key.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/home_routes.dart';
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
    'opens MatchDetailsScreen, ticks MOTM countdown, and submits MOTM vote',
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
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(MatchDetailsScreen), findsOneWidget);
      expect(find.text('42:10'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      expect(find.text('42:05'), findsOneWidget);

      await tester.ensureVisible(find.text('لاوتارو'));
      await tester.pump();
      await tester.tap(find.text('لاوتارو'));
      await tester.pump();

      expect(repo.submittedMotmVotes.single, (
        matchId: 'm-atm',
        playerId: 'p-3',
      ));
      expect(
        find.text('صوّتّ لـلاوتارو · تقدر تغيّر صوتك لحد ما التصويت يقفل'),
        findsOneWidget,
      );
    },
  );
}
