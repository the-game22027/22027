import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';

part 'matches_hub_state.freezed.dart';

@freezed
abstract class MatchesDayGroup with _$MatchesDayGroup {
  const factory MatchesDayGroup({
    required String groupKey,
    required String headerLabel,
    required List<HubMatch> matches,
  }) = _MatchesDayGroup;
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
    String? selectedCompetitionId,
    @Default(false) bool isShowingSavedToast,
  }) = _MatchesHubState;

  List<HubMatch> get filteredMatches {
    final compId = selectedCompetitionId;
    if (compId == null) return dayMatches;
    return [
      for (final match in dayMatches)
        if (match.competitionId == compId) match,
    ];
  }

  List<MatchesDayGroup> get groupedMatches {
    final groups = <MatchesDayGroup>[];
    final indexByKey = <String, int>{};
    for (final match in filteredMatches) {
      final round = match.roundLabel?.trim();
      final hasRound = round != null && round.isNotEmpty;
      final header = hasRound
          ? '${match.competitionName} · $round'
          : match.competitionName;
      final key = '${match.competitionId}::$header';
      final existingIndex = indexByKey[key];
      if (existingIndex == null) {
        indexByKey[key] = groups.length;
        groups.add(
          MatchesDayGroup(groupKey: key, headerLabel: header, matches: [match]),
        );
      } else {
        final current = groups[existingIndex];
        groups[existingIndex] = current.copyWith(
          matches: [...current.matches, match],
        );
      }
    }
    return groups;
  }
}
