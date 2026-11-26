import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/football/domain/models/match_summary.dart';

part 'match_page.freezed.dart';

/// One page of `GET /v1/matches`. [nextCursor] is opaque; `null` means the last page.
@freezed
abstract class MatchPage with _$MatchPage {
  const MatchPage._();

  const factory MatchPage({
    required List<MatchSummary> matches,
    required String? nextCursor,
  }) = _MatchPage;

  bool get hasMorePages => nextCursor != null;
}
