import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';

RevealRound readRevealSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final roundNo = round.readInt('roundNo');
  final deadlines = round.readOptionalObject('deadlines');
  return RevealRound(
    roundNo: roundNo,
    answerKind: previous is RevealRound && previous.roundNo == roundNo
        ? previous.answerKind
        : null,
    stepCount: round.readInt('stepCount'),
    revealedClues: round.readStringList('revealedClues'),
    pointsIfCorrect: round.readOptionalInt('pointsIfCorrect'),
    nextClueAt: deadlines?.readOptionalTimestamp('nextClueAt'),
    buzzHolderParticipantId: round.readOptionalString('buzzHolder'),
    answerDeadlineAt: deadlines?.readOptionalTimestamp('answerDeadlineAt'),
    lockedOutParticipantIds: round.readStringList('lockedOut').toSet(),
  );
}
