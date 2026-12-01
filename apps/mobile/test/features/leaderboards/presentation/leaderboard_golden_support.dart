import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/app_top_bar.dart';
import 'package:the_game/core/design/components/match_nav_bar.dart';
import 'package:the_game/core/errors/app_error.dart';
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

class PresetFilterViewModel extends LeaderboardFilterViewModel {
  PresetFilterViewModel(this.initial);
  final LeaderboardSelection initial;

  @override
  LeaderboardSelection build() => initial;
}

class GoldenLeaderboardsRepository implements LeaderboardsRepository {
  GoldenLeaderboardsRepository({
    required this.rows,
    required this.myRank,
    this.fails = false,
  });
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

Future<void> pumpLeaderboardArtboard(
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
          () => PresetFilterViewModel(selection),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildNightMatchTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        // Like the shell: the page starts under the top bar and ends above the nav bar; the
        // paddings come from the screen, not from the scaffold that holds the bar.
        home: Builder(
          builder: (context) {
            final media = MediaQuery.of(context);
            return Scaffold(
              extendBody: true,
              bottomNavigationBar: MatchNavBar(
                currentTab: AppTab.ranking,
                onTabSelected: (_) {},
                onPlayPressed: () {},
              ),
              body: MediaQuery(
                data: media.copyWith(
                  padding: media.padding.copyWith(
                    top: AppTopBar.heightOf(context),
                    bottom: MatchNavBar.coveredHeightOf(context),
                  ),
                ),
                child: const LeaderboardScreen(),
              ),
            );
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
