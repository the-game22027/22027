/// Read-only leaderboard queries for screens, one provider per query.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_page.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_period.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';
import 'package:the_game/features/leaderboards/leaderboards_providers.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_selection.dart';

final leaderboardPeriodsProvider = FutureProvider.autoDispose
    .family<List<LeaderboardPeriod>, LeaderboardKind>(
      (ref, kind) =>
          ref.watch(leaderboardsRepositoryProvider).fetchPeriods(kind),
    );

/// The first page of a board; later pages come from `fetchPage` with the `nextCursor`.
final leaderboardFirstPageProvider = FutureProvider.autoDispose
    .family<LeaderboardPage, LeaderboardSelection>(
      (ref, selection) => ref
          .watch(leaderboardsRepositoryProvider)
          .fetchPage(
            kind: selection.kind,
            category: selection.category,
            periodKey: selection.periodKey,
          ),
    );

final myRankProvider = FutureProvider.autoDispose
    .family<MyRank, LeaderboardSelection>(
      (ref, selection) => ref
          .watch(leaderboardsRepositoryProvider)
          .fetchMyRank(
            kind: selection.kind,
            category: selection.category,
            periodKey: selection.periodKey,
          ),
    );
