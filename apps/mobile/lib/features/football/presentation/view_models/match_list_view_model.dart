import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/football/domain/models/match_page.dart';
import 'package:the_game/features/football/football_providers.dart';
import 'package:the_game/features/football/presentation/view_models/match_list_state.dart';

/// Loads the first page of matches, then more pages on demand (an endless list).
class MatchListViewModel extends AsyncNotifier<MatchList> {
  MatchListViewModel(this.filter);

  final MatchListFilter filter;
  bool _isLoadingNextPage = false;

  @override
  Future<MatchList> build() async {
    final page = await _fetchPage(cursor: null);
    return MatchList(matches: page.matches, nextCursor: page.nextCursor);
  }

  /// Appends the next page. Does nothing while a page is loading or after the last page.
  /// A failure keeps the matches already loaded and is rethrown for the caller to show.
  Future<void> loadNextPage() async {
    final current = state.value;
    if (current == null || !current.hasMorePages || _isLoadingNextPage) return;
    _isLoadingNextPage = true;
    try {
      final page = await _fetchPage(cursor: current.nextCursor);
      if (!ref.mounted) return;
      state = AsyncData(
        MatchList(
          matches: [...current.matches, ...page.matches],
          nextCursor: page.nextCursor,
        ),
      );
    } finally {
      _isLoadingNextPage = false;
    }
  }

  Future<MatchPage> _fetchPage({required String? cursor}) => ref
      .read(footballRepositoryProvider)
      .fetchMatches(
        kickoffFrom: filter.kickoffFrom,
        kickoffTo: filter.kickoffTo,
        competitionId: filter.competitionId,
        status: filter.status,
        limit: filter.pageSize,
        cursor: cursor,
      );
}

final matchListProvider = AsyncNotifierProvider.autoDispose
    .family<MatchListViewModel, MatchList, MatchListFilter>(
      MatchListViewModel.new,
    );
