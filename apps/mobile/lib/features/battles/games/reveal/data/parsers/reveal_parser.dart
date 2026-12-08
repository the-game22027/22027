import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/reveal/domain/events/reveal_events.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';

GameRoundStarted parseRevealRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return RevealRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    answerKind: RoundAnswerKind(data.readString('answerKind')),
    stepCount: data.readInt('stepCount'),
  );
}

GameRoundEvent parseRevealEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'round:clue':
      return ClueRevealed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        index: data.readInt('index'),
        clue: data.readString('clue'),
        nextClueAt: data.readOptionalTimestamp('nextClueAt'),
        pointsIfCorrect: data.readOptionalInt('pointsIfCorrect'),
      );
    case 'round:buzzed':
      return RoundBuzzed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        answerDeadlineAt: data.readTimestamp('answerDeadlineAt'),
      );
    case 'round:wrong':
      return WrongAnswerGiven(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        answer: _readShownAnswer(data.readOptionalObject('answer')),
        hasTimedOut: data.readBool('timedOut'),
      );
    case 'round:resumed':
      return RevealResumed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        nextClueAt: data.readOptionalTimestamp('nextClueAt'),
      );
  }
  throw FormatException(
    '$eventName is not a BUZZER, WHO_IS_PLAYER and CAREER event',
  );
}

ShownAnswer? _readShownAnswer(JsonObjectReader? answer) {
  if (answer == null) return null;
  if (answer.json.containsKey('number')) {
    return ShownAnswer(number: answer.readNumber('number'));
  }
  if (answer.json.containsKey('text')) {
    return ShownAnswer(text: answer.readString('text'));
  }
  return ShownAnswer(entity: readEntityRef(answer));
}
