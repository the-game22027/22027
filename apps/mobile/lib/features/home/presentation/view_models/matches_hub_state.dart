import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';

part 'matches_hub_state.freezed.dart';

/// Matches that kick off at the same time: one stop on the day's time rail (artboard `MainNextB`).
class MatchesTimeSlot {
  const MatchesTimeSlot({required this.kickoffAt, required this.matches});

  final DateTime kickoffAt;
  final List<HubMatch> matches;

  bool get hasLiveMatch =>
      matches.any((match) => match.status == HubMatchStatus.live);
}

@freezed
abstract class MatchesHubState with _$MatchesHubState {
  const MatchesHubState._();

  const factory MatchesHubState({
    required int selectedDayOffset,
    required int totalPoints,
    required List<HubCompetition> competitions,
    required List<HubMatch> dayMatches,
    required Map<String, HubOwnPrediction> ownPredictions,
    @Default(false) bool isShowingSavedToast,
  }) = _MatchesHubState;

  /// The day's matches that [competitionIds] allow (none chosen = all), grouped by kickoff time,
  /// earliest first.
  List<MatchesTimeSlot> timeSlotsFor(Set<String> competitionIds) {
    final allowed = [
      for (final match in dayMatches)
        if (competitionIds.isEmpty ||
            competitionIds.contains(match.competitionId))
          match,
    ]..sort((a, b) => a.kickoffAt.compareTo(b.kickoffAt));
    final slots = <MatchesTimeSlot>[];
    for (final match in allowed) {
      if (slots.isNotEmpty && slots.last.kickoffAt == match.kickoffAt) {
        slots.last.matches.add(match);
      } else {
        slots.add(
          MatchesTimeSlot(kickoffAt: match.kickoffAt, matches: [match]),
        );
      }
    }
    return slots;
  }
}
