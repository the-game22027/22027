import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';

/// The reveal of an `IMPOSTER` round (`08` §18.4): the secret, who the imposter was, every vote,
/// whether they were caught and how their last guess went, and every clue. A wrong guess never
/// shows what was typed.
class ImposterReveal {
  const ImposterReveal({
    required this.roundNo,
    required this.questionId,
    required this.secret,
    required this.imposterId,
    required this.votes,
    required this.isCaught,
    required this.clues,
    required this.pointsByParticipant,
    this.isGuessRight,
  });

  final int roundNo;
  final String questionId;
  final EntityRef secret;
  final String imposterId;

  /// Voter to whom they voted for (null: no vote).
  final Map<String, String?> votes;
  final bool isCaught;

  /// Null when there was no last guess (not caught).
  final bool? isGuessRight;
  final List<ImposterClue> clues;

  /// What each player scored this round, from `round:result`.
  final Map<String, int> pointsByParticipant;

  int countVotesFor(String participantId) =>
      votes.values.where((target) => target == participantId).length;
}

/// Reads the reveal of an `IMPOSTER` round, or null for another game's reveal.
ImposterReveal? tryReadImposterReveal(RoundEnded ended) {
  final json = ended.reveal;
  if (!json.containsKey('imposterId') || !json.containsKey('secret')) {
    return null;
  }
  final reveal = JsonObjectReader(json, 'imposter reveal');
  final guess = reveal.readOptionalObject('guess');
  final votes = reveal.readObject('votes');
  return ImposterReveal(
    roundNo: ended.roundNo,
    questionId: ended.questionId,
    secret: readEntityRef(reveal.readObject('secret')),
    imposterId: reveal.readString('imposterId'),
    votes: {
      for (final voter in votes.json.keys)
        voter.toString(): votes.readOptionalString(voter.toString()),
    },
    isCaught: reveal.readOptionalBool('caught') ?? false,
    isGuessRight: guess?.readOptionalBool('right'),
    clues: [
      for (final clue in reveal.readObjectList('clues'))
        ImposterClue(
          participantId: clue.readString('participantId'),
          clueRound: clue.readInt('clueRound'),
          text: clue.readOptionalString('text'),
        ),
    ],
    pointsByParticipant: ended.pointsByParticipant,
  );
}
