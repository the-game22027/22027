import 'package:freezed_annotation/freezed_annotation.dart';

part 'hub_match_models.freezed.dart';

/// Server status codes for a football match (`API.md` §5).
enum HubMatchStatus {
  scheduled,
  live,
  finished,
  postponed,
  cancelled,
  abandoned,
  unknown,
}

@freezed
abstract class HubCompetition with _$HubCompetition {
  const factory HubCompetition({
    required String id,
    required String name,
    required String code,

    /// The league logo URL from the server; null shows [code] on a disc.
    String? emblemUrl,
  }) = _HubCompetition;
}

@freezed
abstract class HubTeam with _$HubTeam {
  const HubTeam._();

  const factory HubTeam({
    required String id,
    required String name,
    String? shortName,

    /// The club or national team crest URL from the server.
    String? crestUrl,
  }) = _HubTeam;

  /// Short 3-letter badge code for `MatchCard` and `Details` circles.
  String get badgeCode {
    final candidate = (shortName?.trim().isNotEmpty ?? false)
        ? shortName!.trim()
        : name.trim();
    if (candidate.isEmpty) return '—';
    final upper = candidate.toUpperCase();
    return upper.length <= 3 ? upper : upper.substring(0, 3);
  }
}

@freezed
abstract class HubMatchScore with _$HubMatchScore {
  const factory HubMatchScore({required int home, required int away}) =
      _HubMatchScore;
}

@freezed
abstract class HubMatch with _$HubMatch {
  const factory HubMatch({
    required String id,
    required String competitionId,
    required String competitionName,
    String? competitionEmblemUrl,
    required HubTeam homeTeam,
    required HubTeam awayTeam,
    required DateTime kickoffAt,
    required HubMatchStatus status,
    required bool isPredictable,
    String? roundLabel,
    HubMatchScore? score,
    int? liveMinute,
    int? friendsPredictedCount,
  }) = _HubMatch;
}

@freezed
abstract class HubOwnPrediction with _$HubOwnPrediction {
  const factory HubOwnPrediction({
    required int homeGoals,
    required int awayGoals,
    required bool isLocked,
    int? points,
    String? explanation,

    /// The Man of the Match pick (ADR-0037), or none.
    String? motmPlayerId,

    /// The week's double sits on this prediction (DEC-104).
    @Default(false) bool isDouble,
  }) = _HubOwnPrediction;
}
