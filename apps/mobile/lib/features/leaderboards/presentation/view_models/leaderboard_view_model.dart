import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_page.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';
import 'package:the_game/features/leaderboards/leaderboards_providers.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_board_state.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_selection.dart';

/// Active board and period tab on `LeaderboardScreen` (defaults match `Leaderboard.dc.html`:
/// predictions + monthly).
class LeaderboardFilterViewModel extends Notifier<LeaderboardSelection> {
  @override
  LeaderboardSelection build() => const LeaderboardSelection(
    kind: LeaderboardKind.monthly,
    category: LeaderboardCategory.predictions,
  );

  void selectCategory(LeaderboardCategory category) {
    state = state.copyWith(category: category);
  }

  void selectKind(LeaderboardKind kind) {
    state = state.copyWith(kind: kind);
  }
}

final leaderboardFilterProvider =
    NotifierProvider.autoDispose<
      LeaderboardFilterViewModel,
      LeaderboardSelection
    >(LeaderboardFilterViewModel.new);

/// Loads the first page and the player's rank for [selection], then appends pages on scroll.
class LeaderboardBoardViewModel extends AsyncNotifier<LeaderboardBoardState> {
  LeaderboardBoardViewModel(this.selection);

  final LeaderboardSelection selection;
  bool _isLoadingNextPage = false;

  @override
  Future<LeaderboardBoardState> build() async {
    final repository = ref.read(leaderboardsRepositoryProvider);
    final results = await (
      repository.fetchPage(
        kind: selection.kind,
        category: selection.category,
        periodKey: selection.periodKey,
      ),
      repository.fetchMyRank(
        kind: selection.kind,
        category: selection.category,
        periodKey: selection.periodKey,
      ),
    ).wait;
    final LeaderboardPage page = results.$1;
    final MyRank myRank = results.$2;
    return LeaderboardBoardState(
      rows: page.rows,
      myRank: myRank,
      nextCursor: page.nextCursor,
    );
  }

  Future<void> loadNextPage() async {
    final current = state.value;
    if (current == null || !current.hasMorePages || _isLoadingNextPage) return;
    _isLoadingNextPage = true;
    try {
      final page = await ref
          .read(leaderboardsRepositoryProvider)
          .fetchPage(
            kind: selection.kind,
            category: selection.category,
            periodKey: selection.periodKey,
            cursor: current.nextCursor,
          );
      if (!ref.mounted) return;
      state = AsyncData(
        current.copyWith(
          rows: [...current.rows, ...page.rows],
          nextCursor: page.nextCursor,
        ),
      );
    } finally {
      _isLoadingNextPage = false;
    }
  }
}

final leaderboardBoardProvider = AsyncNotifierProvider.autoDispose
    .family<
      LeaderboardBoardViewModel,
      LeaderboardBoardState,
      LeaderboardSelection
    >(LeaderboardBoardViewModel.new);
