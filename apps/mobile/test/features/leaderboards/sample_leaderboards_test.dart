import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/features/leaderboards/data/repositories/sample_leaderboards_repository.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';

void main() {
  const repository = SampleLeaderboardsRepository();

  test(
    'every period and category has a full board with the player in it',
    () async {
      for (final kind in LeaderboardKind.values) {
        for (final category in LeaderboardCategory.values) {
          final page = await repository.fetchPage(
            kind: kind,
            category: category,
          );
          final mine = await repository.fetchMyRank(
            kind: kind,
            category: category,
          );
          expect(page.rows.length, greaterThan(10));
          // Best first, ranks 1..n.
          expect(page.rows.first.points, greaterThan(page.rows.last.points));
          expect(page.rows.map((row) => row.rank), [
            for (var rank = 1; rank <= page.rows.length; rank++) rank,
          ]);
          expect(page.rows.where((row) => row.isMe), hasLength(1));
          expect(mine.rank, page.rows.firstWhere((row) => row.isMe).rank);
        }
      }
    },
  );

  test('longer periods hold more points', () async {
    Future<int> leaderPoints(LeaderboardKind kind) async =>
        (await repository.fetchPage(
          kind: kind,
          category: LeaderboardCategory.predictions,
        )).rows.first.points;
    expect(
      await leaderPoints(LeaderboardKind.weekly),
      lessThan(await leaderPoints(LeaderboardKind.monthly)),
    );
    expect(
      await leaderPoints(LeaderboardKind.monthly),
      lessThan(await leaderPoints(LeaderboardKind.allTime)),
    );
  });

  test('the sample is for development only', () {
    const flag = AppConfig(
      flavor: AppFlavor.prod,
      apiBaseUrl: 'https://x.test',
      useSampleLeaderboard: true,
    );
    const dev = AppConfig(
      flavor: AppFlavor.dev,
      apiBaseUrl: 'http://x.test',
      useSampleLeaderboard: true,
    );
    const devWithout = AppConfig(
      flavor: AppFlavor.dev,
      apiBaseUrl: 'http://x.test',
    );
    expect(flag.showsSampleLeaderboard, isFalse);
    expect(dev.showsSampleLeaderboard, isTrue);
    expect(devWithout.showsSampleLeaderboard, isFalse);
  });
}
