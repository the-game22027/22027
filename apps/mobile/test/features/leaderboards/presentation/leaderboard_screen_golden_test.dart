import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/match_nav_bar.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_page.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_period.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_row.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';
import 'package:the_game/features/leaderboards/domain/repositories/leaderboards_repository.dart';
import 'package:the_game/features/leaderboards/leaderboards_providers.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_selection.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_view_model.dart';
import 'package:the_game/features/leaderboards/presentation/views/leaderboard_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../leaderboard_fixtures.dart';

class _PresetFilterViewModel extends LeaderboardFilterViewModel {
  _PresetFilterViewModel(this.initial);
  final LeaderboardSelection initial;

  @override
  LeaderboardSelection build() => initial;
}

class _GoldenRepo implements LeaderboardsRepository {
  _GoldenRepo({required this.rows, required this.myRank, this.fails = false});
  final List<LeaderboardRow> rows;
  final MyRank myRank;
  final bool fails;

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
  }) async => fails
      ? throw const ServerUnreachableError()
      : LeaderboardPage(
          period: buildPeriod(key: '2026-11'),
          category: category,
          rows: rows,
          nextCursor: null,
        );

  @override
  Future<MyRank> fetchMyRank({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    String periodKey = currentLeaderboardPeriodKey,
  }) async => fails ? throw const ServerUnreachableError() : myRank;
}

Future<void> _pumpArtboard(
  WidgetTester tester, {
  required LeaderboardsRepository repository,
  Locale locale = const Locale('ar'),
  LeaderboardSelection selection = const LeaderboardSelection(
    kind: LeaderboardKind.monthly,
    category: LeaderboardCategory.predictions,
  ),
}) async {
  tester.view
    ..physicalSize = const Size(780, 2000)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        leaderboardsRepositoryProvider.overrideWithValue(repository),
        leaderboardFilterProvider.overrideWith(
          () => _PresetFilterViewModel(selection),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildNightMatchTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          extendBody: true,
          bottomNavigationBar: MatchNavBar(
            currentTab: AppTab.ranking,
            onTabSelected: (_) {},
            onPlayPressed: () {},
          ),
          body: const LeaderboardScreen(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Leaderboard monthly & weekly states match artboard (AR & EN)', (
    tester,
  ) async {
    const rank42 = MyRank(
      rank: 42,
      points: 186,
      around: [
        LeaderboardRow(
          rank: 41,
          user: PublicUser(id: 'u-41', displayName: 'Omar'),
          points: 192,
          isMe: false,
        ),
      ],
    );
    const rankLead = MyRank(rank: 1, points: 1240, around: []);
    for (final (locale, suffix, names) in [
      (const Locale('ar'), 'ar', arabicSampleNames),
      (const Locale('en'), 'en', englishSampleNames),
    ]) {
      await _pumpArtboard(
        tester,
        locale: locale,
        repository: _GoldenRepo(rows: buildSampleRows(names), myRank: rank42),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/leaderboard_monthly_$suffix.png'),
      );

      await _pumpArtboard(
        tester,
        locale: locale,
        selection: const LeaderboardSelection(
          kind: LeaderboardKind.weekly,
          category: LeaderboardCategory.battles,
        ),
        repository: _GoldenRepo(
          rows: buildSampleRows(names, top: 1240),
          myRank: rankLead,
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/leaderboard_weekly_$suffix.png'),
      );
    }
  });

  testWidgets('Leaderboard empty and error states render cleanly', (
    tester,
  ) async {
    const emptyRank = MyRank(rank: null, points: 0, around: []);
    await _pumpArtboard(
      tester,
      repository: _GoldenRepo(rows: const [], myRank: emptyRank),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/leaderboard_empty_ar.png'),
    );

    await _pumpArtboard(
      tester,
      repository: _GoldenRepo(rows: const [], myRank: emptyRank, fails: true),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/leaderboard_error_ar.png'),
    );
  });
}
