import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/public_user_mapper.dart';
import 'package:the_game/core/time/parse_server_timestamp.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

HubMatchStatus convertHubMatchStatus(String code) => switch (code) {
  'SCHEDULED' => HubMatchStatus.scheduled,
  'LIVE' || 'IN_PLAY' || 'PAUSED' => HubMatchStatus.live,
  'FINISHED' => HubMatchStatus.finished,
  'POSTPONED' => HubMatchStatus.postponed,
  'CANCELLED' => HubMatchStatus.cancelled,
  'ABANDONED' => HubMatchStatus.abandoned,
  _ => HubMatchStatus.unknown,
};

HubCompetition convertHubCompetition(CompetitionDto dto) =>
    HubCompetition(id: dto.id, name: dto.name, code: dto.code);

HubMatch convertHubMatchSummary(MatchSummaryDto dto) => HubMatch(
  id: dto.id,
  competitionId: dto.competition.id,
  competitionName: dto.competition.name,
  roundLabel: dto.roundLabel,
  homeTeam: HubTeam(
    id: dto.homeTeam.id,
    name: dto.homeTeam.name,
    shortName: dto.homeTeam.shortName,
  ),
  awayTeam: HubTeam(
    id: dto.awayTeam.id,
    name: dto.awayTeam.name,
    shortName: dto.awayTeam.shortName,
  ),
  kickoffAt: parseServerTimestamp(dto.kickoffAt),
  status: convertHubMatchStatus(dto.status.value),
  score: dto.score == null
      ? null
      : HubMatchScore(
          home: dto.score!.home.toInt(),
          away: dto.score!.away.toInt(),
        ),
  isPredictable: dto.predictable,
);

({HubMatch match, DateTime? endedAt, DateTime serverTime})
convertHubMatchDetail(MatchDetailDto dto) => (
  match: HubMatch(
    id: dto.id,
    competitionId: dto.competition.id,
    competitionName: dto.competition.name,
    roundLabel: dto.roundLabel,
    homeTeam: HubTeam(
      id: dto.homeTeam.id,
      name: dto.homeTeam.name,
      shortName: dto.homeTeam.shortName,
    ),
    awayTeam: HubTeam(
      id: dto.awayTeam.id,
      name: dto.awayTeam.name,
      shortName: dto.awayTeam.shortName,
    ),
    kickoffAt: parseServerTimestamp(dto.kickoffAt),
    status: convertHubMatchStatus(dto.status.value),
    score: dto.score == null
        ? null
        : HubMatchScore(
            home: dto.score!.home.toInt(),
            away: dto.score!.away.toInt(),
          ),
    isPredictable: dto.predictable,
  ),
  endedAt: parseOptionalServerTimestamp(dto.endedAt),
  serverTime: parseServerTimestamp(dto.serverTime),
);

HubOwnPrediction? convertHubOwnPrediction(PredictionDto dto) {
  if (dto.status == PredictionDtoStatusEnum.VOID) return null;
  for (final pick in dto.picks) {
    final home = pick.home;
    final away = pick.away;
    if (pick.type == PredictionPickDtoTypeEnum.EXACT_SCORE &&
        home != null &&
        away != null) {
      return HubOwnPrediction(
        homeGoals: home.toInt(),
        awayGoals: away.toInt(),
        isLocked: dto.locked,
      );
    }
  }
  return null;
}

List<HubFriendPick> convertHubFriendPredictions(
  FriendPredictionPageDto page, {
  HubMatchScore? finalScore,
}) => [
  for (final item in page.items)
    if (item.status.value != 'VOID') _convertSingleFriend(item, finalScore),
];

HubFriendPick _convertSingleFriend(
  FriendPredictionDto item,
  HubMatchScore? finalScore,
) {
  int? homeGoals;
  int? awayGoals;
  for (final pick in item.picks) {
    if (pick.type == PredictionPickDtoTypeEnum.EXACT_SCORE &&
        pick.home != null &&
        pick.away != null) {
      homeGoals = pick.home!.toInt();
      awayGoals = pick.away!.toInt();
      break;
    }
  }
  final points = item.score?.points.toInt();
  final isExactHit =
      points != null &&
      points > 0 &&
      finalScore != null &&
      homeGoals == finalScore.home &&
      awayGoals == finalScore.away;
  return HubFriendPick(
    user: convertPublicUser(item.user),
    homeGoals: homeGoals,
    awayGoals: awayGoals,
    points: points,
    isExactHit: isExactHit,
  );
}
