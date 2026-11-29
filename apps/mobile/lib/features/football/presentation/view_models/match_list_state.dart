import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/football/domain/models/football_codes.dart';
import 'package:the_game/features/football/domain/models/match_summary.dart';

part 'match_list_state.freezed.dart';

/// The filters of one match list. Equal filters share one list.
@freezed
abstract class MatchListFilter with _$MatchListFilter {
  const factory MatchListFilter({
    DateTime? kickoffFrom,
    DateTime? kickoffTo,
    String? competitionId,
    MatchStatus? status,
    @Default(20) int pageSize,
  }) = _MatchListFilter;
}

/// The matches loaded so far for one filter.
@freezed
abstract class MatchList with _$MatchList {
  const MatchList._();

  const factory MatchList({
    required List<MatchSummary> matches,
    required String? nextCursor,
  }) = _MatchList;

  bool get hasMorePages => nextCursor != null;
}
