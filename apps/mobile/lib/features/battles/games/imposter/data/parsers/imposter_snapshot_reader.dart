import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/imposter/data/parsers/imposter_parser.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';

/// The snapshot has what was already revealed: the secret only for non-imposters, the votes and the
/// imposter only after the reveal, and your own vote.
ImposterRound readImposterSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final secret = round.readOptionalObject('secret');
  final votes = round.readOptionalObject('votes');
  final turn = round.readOptionalObject('turn');
  return ImposterRound(
    roundNo: round.readInt('roundNo'),
    order: round.readStringList('order'),
    clueRounds: round.readInt('clueRounds'),
    maxClueLength: round.readInt('maxClueLength'),
    isImposter: round.readBool('isImposter'),
    secret: secret == null ? null : readEntityRef(secret),
    phase: switch (round.readString('phase')) {
      'VOTING' => ImposterPhase.voting,
      'GUESSING' => ImposterPhase.guessing,
      'CLOSED' => ImposterPhase.closed,
      _ => ImposterPhase.clues,
    },
    turn: turn == null
        ? null
        : ImposterTurnView(
            participantId: turn.readString('participantId'),
            clueRound: turn.readInt('clueRound'),
            clueDeadlineAt: turn.readTimestamp('clueDeadlineAt'),
          ),
    clues: [
      for (final clue in round.readObjectList('clues')) readImposterClue(clue),
    ],
    votedParticipantIds: round.readStringList('voted'),
    yourVote: round.readOptionalString('myVote'),
    voteDeadlineAt: round.readOptionalTimestamp('voteDeadlineAt'),
    imposterId: round.readOptionalString('imposterId'),
    votes: votes == null ? null : readImposterVotes(votes),
    isCaught: round.readOptionalBool('caught'),
    guessDeadlineAt: round.readOptionalTimestamp('guessDeadlineAt'),
  );
}
