import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/mines/data/parsers/mines_parser.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';

MinesRound readMinesSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final deadlines = round.readOptionalObject('deadlines');
  return MinesRound(
    roundNo: round.readInt('roundNo'),
    criteria: readMinesCriteria(round.readObjectList('criteria')),
    answerCount: round.readInt('answerCount'),
    phase: switch (round.readOptionalString('phase')) {
      'TURNS' => MinesPhase.turns,
      'CLOSED' => MinesPhase.closed,
      _ => MinesPhase.burying,
    },
    minesPerPlayer: round.readOptionalInt('minesPerPlayer'),
    buryDeadlineAt: round.readOptionalTimestamp('buryDeadlineAt'),
    yourMines: round.json.containsKey('yourMines')
        ? readMines(round.readObjectList('yourMines'))
        : const [],
    wrongTriesLeft: round.readOptionalInt('wrongTriesLeft'),
    explodedMines: [
      if (round.json.containsKey('exploded'))
        for (final mine in round.readObjectList('exploded'))
          ExplodedMine(
            buriedByParticipantId: mine.readString('buriedBy'),
            player: readEntityRef(mine.readObject('player')),
          ),
    ],
    saidAnswers: [
      if (round.json.containsKey('said'))
        for (final said in round.readObjectList('said'))
          MinesSaidAnswer(
            participantId: said.readString('participantId'),
            outcome: findMinesAnswerOutcomeByCode(said.readString('outcome')),
            player: switch (said.readOptionalObject('player')) {
              final player? => readEntityRef(player),
              null => null,
            },
          ),
    ],
    heartsByParticipant: round.json.containsKey('hearts')
        ? readCountsByParticipant(round.readObjectList('hearts'), 'hearts')
        : const {},
    answersLeft: round.readOptionalInt('answersLeft'),
    minesLeftByParticipant: round.json.containsKey('minesLeft')
        ? readCountsByParticipant(
            round.readObjectList('minesLeft'),
            'minesLeft',
          )
        : const {},
    turnParticipantId: round.readOptionalString('turnOf'),
    turnNo: round.readOptionalInt('turnNo') ?? 0,
    turnDeadlineAt: deadlines?.readOptionalTimestamp('turnDeadlineAt'),
    detectorUsesLeft: round.readOptionalInt('detectorUsesLeft'),
  );
}
