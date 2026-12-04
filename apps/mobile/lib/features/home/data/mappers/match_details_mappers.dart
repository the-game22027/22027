/// The match details DTOs (timeline, lineups, preview, Man of the Match) as home domain models.
library;

import 'package:api_client/api_client.dart';

import 'package:the_game/core/time/parse_server_timestamp.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/domain/models/hub_motm_models.dart';
import 'package:the_game/features/home/domain/models/hub_preview_models.dart';

HubSide _side(String value) => value == 'AWAY' ? HubSide.away : HubSide.home;

HubEventType _eventType(String type) => switch (type) {
  'GOAL' => HubEventType.goal,
  'OWN_GOAL' => HubEventType.ownGoal,
  'PENALTY_GOAL' => HubEventType.penaltyGoal,
  'MISSED_PENALTY' => HubEventType.missedPenalty,
  'YELLOW' => HubEventType.yellowCard,
  'RED' => HubEventType.redCard,
  'SUBSTITUTION' => HubEventType.substitution,
  _ => HubEventType.unknown,
};

HubStatKey _statKey(String key) => switch (key) {
  'POSSESSION' => HubStatKey.possession,
  'SHOTS' => HubStatKey.shots,
  'SHOTS_ON_TARGET' => HubStatKey.shotsOnTarget,
  'CORNERS' => HubStatKey.corners,
  _ => HubStatKey.unknown,
};

List<HubMatchEvent> convertHubMatchEvents(MatchTimelineDto dto) => [
  for (final event in dto.items)
    HubMatchEvent(
      side: _side(event.side.value),
      minute: event.minute.toInt(),
      extraMinute: event.extraMinute?.toInt(),
      type: _eventType(event.type),
      playerName: event.playerName,
      relatedPlayerName: event.relatedPlayerName,
    ),
];

List<HubTeamStat> convertHubTeamStats(MatchTimelineDto dto) => [
  for (final stat in dto.stats)
    if (_statKey(stat.key) != HubStatKey.unknown)
      HubTeamStat(
        key: _statKey(stat.key),
        home: stat.home.toDouble(),
        away: stat.away.toDouble(),
      ),
];

HubLineupPlayer _lineupPlayer(LineupPlayerDto player) => HubLineupPlayer(
  playerId: player.playerId,
  name: player.name,
  shirtNumber: player.shirtNumber?.toInt(),
  gridRow: player.grid?.row.toInt(),
  gridColumn: player.grid?.column.toInt(),
  rating: player.rating?.toDouble(),
);

List<HubLineup> convertHubLineups(MatchLineupsDto dto) => [
  for (final team in dto.items)
    HubLineup(
      side: _side(team.side.value),
      formation: team.formation,
      starters: [for (final player in team.starters) _lineupPlayer(player)],
      bench: [for (final player in team.bench) _lineupPlayer(player)],
    ),
];

HubFormResult? _formResult(TeamFormDtoResultsEnum result) => switch (result) {
  TeamFormDtoResultsEnum.W => HubFormResult.win,
  TeamFormDtoResultsEnum.D => HubFormResult.draw,
  TeamFormDtoResultsEnum.L => HubFormResult.loss,
  TeamFormDtoResultsEnum.unknownDefaultOpenApi => null,
};

HubTeamForm _teamForm(TeamFormDto form) => HubTeamForm(
  results: [for (final result in form.results) ?_formResult(result)],
  standing: form.standing == null
      ? null
      : HubTeamStanding(
          position: form.standing!.position.toInt(),
          points: form.standing!.points.toInt(),
          competitionName: form.standing!.competitionName,
        ),
);

HubMatchPreview convertHubMatchPreview(MatchPreviewDto dto) {
  final headToHead = dto.headToHead;
  return HubMatchPreview(
    homeForm: _teamForm(dto.form.home),
    awayForm: _teamForm(dto.form.away),
    headToHead: headToHead == null
        ? null
        : HubHeadToHead(
            homeWins: headToHead.homeWins.toInt(),
            draws: headToHead.draws.toInt(),
            awayWins: headToHead.awayWins.toInt(),
            meetings: [
              for (final meeting in headToHead.meetings)
                HubMeeting(
                  kickoffAt: parseServerTimestamp(meeting.kickoffAt),
                  homeTeamName: meeting.homeTeamName,
                  awayTeamName: meeting.awayTeamName,
                  homeScore: meeting.homeScore.toInt(),
                  awayScore: meeting.awayScore.toInt(),
                  competitionName: meeting.competitionName,
                  winner: switch (meeting.winner?.value) {
                    'HOME' => HubSide.home,
                    'AWAY' => HubSide.away,
                    _ => null,
                  },
                ),
            ],
          ),
  );
}

HubMotmStatus _motmStatus(ManOfTheMatchDtoStatusEnum status) =>
    switch (status) {
      ManOfTheMatchDtoStatusEnum.OPEN => HubMotmStatus.open,
      ManOfTheMatchDtoStatusEnum.LOCKED => HubMotmStatus.locked,
      ManOfTheMatchDtoStatusEnum.DECIDED => HubMotmStatus.decided,
      ManOfTheMatchDtoStatusEnum.NO_RESULT => HubMotmStatus.noResult,
      _ => HubMotmStatus.waitingForLineups,
    };

List<HubMotmPlayer> _motmPlayers(List<MotmPlayerDto> players) => [
  for (final player in players)
    HubMotmPlayer(
      playerId: player.playerId,
      name: player.name,
      side: _side(player.side.value),
      rating: player.rating.toDouble(),
    ),
];

HubMotmStanding convertHubMotmStanding(ManOfTheMatchDto dto) => HubMotmStanding(
  status: _motmStatus(dto.status),
  leaders: _motmPlayers(dto.leaders),
  winners: _motmPlayers(dto.winners),
);
