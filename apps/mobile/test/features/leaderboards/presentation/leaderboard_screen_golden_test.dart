import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/leaderboards/data/repositories/sample_leaderboards_repository.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_row.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_selection.dart';

import '../leaderboard_fixtures.dart';
import 'leaderboard_golden_support.dart';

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
      await pumpLeaderboardArtboard(
        tester,
        locale: locale,
        repository: GoldenLeaderboardsRepository(
          rows: buildSampleRows(names),
          myRank: rank42,
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/leaderboard_monthly_$suffix.png'),
      );

      await pumpLeaderboardArtboard(
        tester,
        locale: locale,
        selection: const LeaderboardSelection(
          kind: LeaderboardKind.weekly,
          category: LeaderboardCategory.battles,
        ),
        repository: GoldenLeaderboardsRepository(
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
    await pumpLeaderboardArtboard(
      tester,
      repository: GoldenLeaderboardsRepository(
        rows: const [],
        myRank: emptyRank,
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/leaderboard_empty_ar.png'),
    );

    await pumpLeaderboardArtboard(
      tester,
      repository: GoldenLeaderboardsRepository(
        rows: const [],
        myRank: emptyRank,
        fails: true,
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/leaderboard_error_ar.png'),
    );
  });

  testWidgets('the development sample: a full board in both languages', (
    tester,
  ) async {
    for (final (locale, suffix) in [
      (const Locale('ar'), 'ar'),
      (const Locale('en'), 'en'),
    ]) {
      await pumpLeaderboardArtboard(
        tester,
        locale: locale,
        repository: const SampleLeaderboardsRepository(),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/leaderboard_sample_$suffix.png'),
      );
    }
  });
}
