import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';

part 'hub_preview_models.freezed.dart';

enum HubFormResult { win, draw, loss }

/// A past meeting of the two teams; [winner] is seen from this match (null = draw).
@freezed
abstract class HubMeeting with _$HubMeeting {
  const factory HubMeeting({
    required DateTime kickoffAt,
    required String homeTeamName,
    required String awayTeamName,
    required int homeScore,
    required int awayScore,
    HubSide? winner,
    String? competitionName,
  }) = _HubMeeting;
}

@freezed
abstract class HubHeadToHead with _$HubHeadToHead {
  const factory HubHeadToHead({
    required List<HubMeeting> meetings,
    required int homeWins,
    required int draws,
    required int awayWins,
  }) = _HubHeadToHead;
}

@freezed
abstract class HubTeamStanding with _$HubTeamStanding {
  const factory HubTeamStanding({
    required int position,
    required int points,
    required String competitionName,
  }) = _HubTeamStanding;
}

/// The last results before kickoff, newest first, and the table position if the league has one.
@freezed
abstract class HubTeamForm with _$HubTeamForm {
  const factory HubTeamForm({
    required List<HubFormResult> results,
    HubTeamStanding? standing,
  }) = _HubTeamForm;
}

@freezed
abstract class HubMatchPreview with _$HubMatchPreview {
  const factory HubMatchPreview({
    required HubTeamForm homeForm,
    required HubTeamForm awayForm,
    HubHeadToHead? headToHead,
  }) = _HubMatchPreview;
}
