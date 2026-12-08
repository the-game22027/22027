/// Readers of the JSON pieces several battle events share.
library;

import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/rock_paper_scissors.dart';

List<RockPaperScissorsPick> readRockPaperScissorsPicks(
  List<JsonObjectReader> picks,
) => [
  for (final pick in picks)
    RockPaperScissorsPick(
      participantId: pick.readString('participantId'),
      choice: findRockPaperScissorsChoiceByCode(pick.readString('choice')),
      wasPickedByServer: pick.readBool('auto'),
    ),
];

List<ParticipantScore> readParticipantScores(List<JsonObjectReader> scores) => [
  for (final score in scores)
    ParticipantScore(
      participantId: score.readString('participantId'),
      score: score.readInt('score'),
    ),
];

List<BattlePlayer> readBattlePlayers(List<JsonObjectReader> players) => [
  for (final player in players)
    () {
      final user = player.readOptionalObject('user');
      final bot = player.readOptionalObject('bot');
      return BattlePlayer(
        participantId: player.readString('participantId'),
        kind: switch (player.readString('kind')) {
          'HUMAN' => BattlePlayerKind.human,
          'BOT' => BattlePlayerKind.bot,
          _ => BattlePlayerKind.unknown,
        },
        seat: player.readInt('seat'),
        displayName:
            user?.readString('displayName') ??
            bot?.readString('displayName') ??
            '',
        userId: user?.readString('id'),
        avatarUrl:
            user?.readOptionalString('avatarUrl') ??
            bot?.readOptionalString('avatarUrl'),
        hasForfeited: player.readOptionalBool('forfeited') ?? false,
      );
    }(),
];

List<BattlePlayer> readPlayersOfEventData(JsonObjectReader data) =>
    readBattlePlayers(data.readObjectList('players'));

/// A room as the socket sends it (`room:updated`, the `room:resync` ack).
/// `segments` of `battle:found` or a snapshot; empty when the server sends none.
List<BattleSegment> readBattleSegments(JsonObjectReader data) => [
  if (data.json.containsKey('segments'))
    for (final segment in data.readObjectList('segments'))
      BattleSegment(
        segmentNo: segment.readInt('segmentNo'),
        gameType: findGameTypeByCode(segment.readString('gameType')),
        roundCount: segment.readInt('roundCount'),
        results: segment.json.containsKey('results')
            ? readSegmentResults(segment.readObjectList('results'))
            : null,
      ),
];

List<SegmentResult> readSegmentResults(List<JsonObjectReader> results) => [
  for (final line in results)
    SegmentResult(
      participantId: line.readString('participantId'),
      points: line.readInt('points'),
      place: line.readInt('place'),
      placePoints: line.readInt('placePoints'),
    ),
];

/// `battle:hold` and a snapshot's `hold` (`08` §2.5).
BattleHold readBattleHold(JsonObjectReader data) => BattleHold(
  nextRoundNo: data.readInt('nextRoundNo'),
  deadlineAt: data.readTimestamp('deadlineAt'),
  readyParticipantIds: data.readStringList('readyParticipantIds').toSet(),
);
