import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';

part 'matches_hub_state.freezed.dart';

/// Matches of one competition on the selected day, ordered earliest kickoff first.
class MatchesCompetitionGroup {
  const MatchesCompetitionGroup({
    required this.competitionId,
    required this.competitionName,
    required this.competitionCode,
    required this.matches,
    this.competitionEmblemUrl,
    this.roundLabel,
  });

  final String competitionId;
  final String competitionName;
  final String competitionCode;
  final String? competitionEmblemUrl;
  final String? roundLabel;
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

    /// When the server sent the week; locks and countdowns are read against it.
    required DateTime serverTime,
    @Default(false) bool isShowingSavedToast,
  }) = _MatchesHubState;

  /// Chosen competition ids restricted to leagues playing on the selected day.
  Set<String> activeFilterFor(Set<String> chosen) {
    final counts = dayMatchesPerCompetition;
    return {
      for (final id in chosen)
        if (counts.containsKey(id)) id,
    };
  }

  /// Match counts per competition on the selected day only (never a static list of all leagues).
  Map<String, int> get dayMatchesPerCompetition {
    final counts = <String, int>{};
    for (final match in dayMatches) {
      counts.update(match.competitionId, (n) => n + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  /// Competitions that actually have matches on the selected day, in the server's order.
  List<HubCompetition> get dayCompetitions {
    final counts = dayMatchesPerCompetition;
    if (counts.isEmpty) return const [];
    final listed = <HubCompetition>[
      for (final competition in competitions)
        if (counts.containsKey(competition.id)) competition,
    ];
    final seen = {for (final competition in listed) competition.id};
    for (final match in dayMatches) {
      if (seen.add(match.competitionId)) {
        listed.add(
          HubCompetition(
            id: match.competitionId,
            name: match.competitionName,
            code: '',
            emblemUrl: match.competitionEmblemUrl,
          ),
        );
      }
    }
    return listed;
  }

  /// The day's matches that [competitionIds] allow (none chosen = all), grouped by competition.
  /// Leagues with a live match appear first, then in the server's competition order.
  List<MatchesCompetitionGroup> competitionGroupsFor(
    Set<String> competitionIds,
  ) {
    final allowed = [
      for (final match in dayMatches)
        if (competitionIds.isEmpty ||
            competitionIds.contains(match.competitionId))
          match,
    ];
    final grouped = <String, List<HubMatch>>{};
    for (final match in allowed) {
      grouped.putIfAbsent(match.competitionId, () => []).add(match);
    }
    final competitionOrder = <String, int>{
      for (var i = 0; i < competitions.length; i++) competitions[i].id: i,
    };
    final competitionsById = <String, HubCompetition>{
      for (final competition in competitions) competition.id: competition,
    };

    final groups = <MatchesCompetitionGroup>[
      for (final MapEntry(key: id, value: bucket) in grouped.entries)
        _buildGroup(id, bucket, competitionsById[id]),
    ];

    groups.sort((a, b) {
      if (a.hasLiveMatch != b.hasLiveMatch) {
        return a.hasLiveMatch ? -1 : 1;
      }
      final orderA = competitionOrder[a.competitionId];
      final orderB = competitionOrder[b.competitionId];
      if (orderA != null && orderB != null && orderA != orderB) {
        return orderA.compareTo(orderB);
      }
      if (orderA != null && orderB == null) return -1;
      if (orderA == null && orderB != null) return 1;
      return a.matches.first.kickoffAt.compareTo(b.matches.first.kickoffAt);
    });
    return groups;
  }

  MatchesCompetitionGroup _buildGroup(
    String competitionId,
    List<HubMatch> bucket,
    HubCompetition? knownCompetition,
  ) {
    final knownCode = knownCompetition?.code;
    final sorted = [...bucket]
      ..sort((a, b) {
        final byTime = a.kickoffAt.compareTo(b.kickoffAt);
        if (byTime != 0) return byTime;
        return _statusOrder(a.status).compareTo(_statusOrder(b.status));
      });
    final first = sorted.first;
    final rounds = {
      for (final match in sorted)
        if (match.roundLabel?.trim().isNotEmpty ?? false)
          match.roundLabel!.trim(),
    };
    final fallbackCode = first.competitionName.trim().toUpperCase();
    final code = (knownCode != null && knownCode.trim().isNotEmpty)
        ? knownCode.trim()
        : (fallbackCode.length <= 3
              ? fallbackCode
              : fallbackCode.substring(0, 3));
    return MatchesCompetitionGroup(
      competitionId: competitionId,
      competitionName: first.competitionName,
      competitionCode: code.isEmpty ? '—' : code,
      competitionEmblemUrl:
          knownCompetition?.emblemUrl ?? first.competitionEmblemUrl,
      roundLabel: rounds.length == 1 ? rounds.first : null,
      matches: sorted,
    );
  }

  static int _statusOrder(HubMatchStatus status) => switch (status) {
    HubMatchStatus.live => 0,
    HubMatchStatus.scheduled => 1,
    HubMatchStatus.finished => 2,
    HubMatchStatus.postponed => 3,
    HubMatchStatus.cancelled ||
    HubMatchStatus.abandoned ||
    HubMatchStatus.unknown => 4,
  };
}
