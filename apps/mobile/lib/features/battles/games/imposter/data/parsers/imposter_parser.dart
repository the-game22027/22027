import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/imposter/domain/events/imposter_events.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';

GameRoundStarted parseImposterRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  final secret = data.readOptionalObject('secret');
  return ImposterRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    order: data.readStringList('order'),
    clueRounds: data.readInt('clueRounds'),
    maxClueLength: data.readInt('maxClueLength'),
    isImposter: data.readBool('isImposter'),
    secret: secret == null ? null : readEntityRef(secret),
  );
}

GameRoundEvent parseImposterEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'imposter:turn':
      return ImposterTurnStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        turn: ImposterTurnView(
          participantId: data.readString('participantId'),
          clueRound: data.readInt('clueRound'),
          clueDeadlineAt: data.readTimestamp('clueDeadlineAt'),
        ),
      );
    case 'imposter:clue':
      return ImposterClueGiven(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        clue: readImposterClue(data),
      );
    case 'imposter:vote-open':
      return ImposterVoteOpened(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        voteDeadlineAt: data.readTimestamp('voteDeadlineAt'),
      );
    case 'imposter:voted':
      return ImposterVoted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
      );
    case 'imposter:revealed':
      return ImposterRevealed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        imposterId: data.readString('imposterId'),
        votes: readImposterVotes(data.readObject('votes')),
        isCaught: data.readBool('caught'),
        guessDeadlineAt: data.readOptionalTimestamp('guessDeadlineAt'),
      );
  }
  throw FormatException('$eventName is not a IMPOSTER event');
}

ImposterClue readImposterClue(JsonObjectReader clue) => ImposterClue(
  participantId: clue.readString('participantId'),
  clueRound: clue.readInt('clueRound'),
  text: clue.readOptionalString('text'),
);

/// Who each player voted for, `null` for no vote; only the reveal and the snapshot after it have it.
Map<String, String?> readImposterVotes(JsonObjectReader votes) => {
  for (final voter in votes.json.keys) voter: votes.readOptionalString(voter),
};
