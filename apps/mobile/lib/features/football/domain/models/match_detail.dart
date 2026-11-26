import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/football/domain/models/match_summary.dart';

part 'match_detail.freezed.dart';

@freezed
abstract class MatchDetail with _$MatchDetail {
  const factory MatchDetail({
    required MatchSummary match,

    /// The server clock when the response was built: countdowns use it, not the device clock.
    required DateTime serverTime,
    DateTime? endedAt,
  }) = _MatchDetail;
}
