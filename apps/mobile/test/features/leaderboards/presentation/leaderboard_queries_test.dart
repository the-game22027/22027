import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_page.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';
import 'package:the_game/features/leaderboards/leaderboards_providers.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_queries.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_selection.dart';

import '../leaderboard_fixtures.dart';
import 'fake_leaderboards_repository.dart';

void main() {
  test(
    'equal selections share one provider instance and pass filters',
    () async {
      final period = buildPeriod();
      final repository = FakeLeaderboardsRepository(
        periods: [period],
        page: LeaderboardPage(
          period: period,
          category: LeaderboardCategory.battles,
          rows: [buildRow(1, isMe: true)],
          nextCursor: null,
        ),
        myRank: MyRank(rank: 1, points: 99, around: [buildRow(1, isMe: true)]),
      );
      final container = ProviderContainer(
        overrides: [
          leaderboardsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      const first = LeaderboardSelection(
        kind: LeaderboardKind.weekly,
        category: LeaderboardCategory.battles,
      );
      const same = LeaderboardSelection(
        kind: LeaderboardKind.weekly,
        category: LeaderboardCategory.battles,
      );
      container.listen(leaderboardFirstPageProvider(first), (_, _) {});

      final periods = await container.read(
        leaderboardPeriodsProvider(LeaderboardKind.weekly).future,
      );
      final page = await container.read(
        leaderboardFirstPageProvider(first).future,
      );
      await container.read(leaderboardFirstPageProvider(same).future);
      final rank = await container.read(myRankProvider(first).future);

      expect(periods, [period]);
      expect(page.rows.single.isMe, isTrue);
      expect(rank.rank, 1);
      expect(repository.fetchedSelections, [
        (
          kind: LeaderboardKind.weekly,
          category: LeaderboardCategory.battles,
          key: 'current',
        ),
        (
          kind: LeaderboardKind.weekly,
          category: LeaderboardCategory.battles,
          key: 'current',
        ),
      ]);
    },
  );
}
