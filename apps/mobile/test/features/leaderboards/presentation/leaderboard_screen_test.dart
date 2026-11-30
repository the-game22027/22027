import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_page.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_period.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';
import 'package:the_game/features/leaderboards/domain/repositories/leaderboards_repository.dart';
import 'package:the_game/features/leaderboards/leaderboards_providers.dart';
import 'package:the_game/features/leaderboards/presentation/views/leaderboard_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../leaderboard_fixtures.dart';

class _ScriptedLeaderboardsRepository implements LeaderboardsRepository {
  final List<
    ({
      LeaderboardKind kind,
      LeaderboardCategory category,
      String? cursor,
      String endpoint,
    })
  >
  calls = [];
  bool failNextPageFetch = false;

  @override
  Future<List<LeaderboardPeriod>> fetchPeriods(LeaderboardKind kind) async => [
    buildPeriod(),
  ];

  @override
  Future<LeaderboardPage> fetchPage({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    String periodKey = currentLeaderboardPeriodKey,
    int? limit,
    String? cursor,
  }) async {
    calls.add((
      kind: kind,
      category: category,
      cursor: cursor,
      endpoint: 'page',
    ));
    if (failNextPageFetch) {
      throw const ServerUnreachableError();
    }
    if (cursor == 'c2') {
      return LeaderboardPage(
        period: buildPeriod(),
        category: category,
        rows: [for (var rank = 16; rank <= 20; rank++) buildRow(rank)],
        nextCursor: null,
      );
    }
    return LeaderboardPage(
      period: buildPeriod(),
      category: category,
      rows: [for (var rank = 1; rank <= 15; rank++) buildRow(rank)],
      nextCursor: 'c2',
    );
  }

  @override
  Future<MyRank> fetchMyRank({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    String periodKey = currentLeaderboardPeriodKey,
  }) async {
    calls.add((
      kind: kind,
      category: category,
      cursor: null,
      endpoint: 'myRank',
    ));
    if (failNextPageFetch) {
      throw const ServerUnreachableError();
    }
    return MyRank(rank: 42, points: 88, around: [buildRow(41)]);
  }
}

Future<void> _pumpScreen(
  WidgetTester tester,
  LeaderboardsRepository repository, {
  Locale locale = const Locale('ar'),
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [leaderboardsRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildNightMatchTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const LeaderboardScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'switches the board with the sliding switch and the period from its dropdown',
    (tester) async {
      final repository = _ScriptedLeaderboardsRepository();
      await _pumpScreen(tester, repository);

      // No prize notice any more (PO, 2026-12-01); the period is a control, the board a switch.
      expect(find.textContaining('جايزة'), findsNothing);
      expect(find.text('#42'), findsOneWidget);
      expect(find.text('الشهر'), findsOneWidget);

      await tester.tap(find.text('ماتشات الأسئلة'));
      await tester.pumpAndSettle();
      expect(
        repository.calls.any(
          (call) =>
              call.category == LeaderboardCategory.battles &&
              call.kind == LeaderboardKind.monthly,
        ),
        isTrue,
      );

      // The period drops a menu under its control.
      await tester.tap(find.text('الشهر'));
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemButton), findsNWidgets(4));
      await tester.tap(find.text('الأسبوع'));
      await tester.pumpAndSettle();
      expect(
        repository.calls.any(
          (call) =>
              call.category == LeaderboardCategory.battles &&
              call.kind == LeaderboardKind.weekly,
        ),
        isTrue,
      );
    },
  );

  testWidgets('appends next page on scroll and retries after an error', (
    tester,
  ) async {
    final repository = _ScriptedLeaderboardsRepository()
      ..failNextPageFetch = true;
    await _pumpScreen(tester, repository);
    expect(find.text('حاول مرة أخرى'), findsOneWidget);

    repository.failNextPageFetch = false;
    await tester.tap(find.text('حاول مرة أخرى'));
    await tester.pumpAndSettle();

    expect(find.text('User 1'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();

    expect(repository.calls.any((call) => call.cursor == 'c2'), isTrue);
    expect(find.text('User 16'), findsOneWidget);
  });
}
