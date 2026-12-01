import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';

/// How a rally ended (`08` §15.3): someone missed, no pass type was left, 20 passes, or a forfeit.
enum OneTwoEndReason { missed, deadEnd, maxPasses, forfeit }

/// The receiver who lost the rally: why, and the pass they could not return.
class OneTwoMiss {
  const OneTwoMiss({
    required this.participantId,
    required this.reason,
    required this.passType,
  });

  final String participantId;

  /// `WRONG`, `BURNED` or `TIME_UP`.
  final String reason;
  final String passType;
}

/// The reveal of a `ONE_TWO` rally: the seed, every return with its evidence, how it ended, and
/// up to 3 right names nobody said.
class OneTwoReveal {
  const OneTwoReveal({
    required this.roundNo,
    required this.questionId,
    required this.seed,
    required this.chain,
    required this.endReason,
    required this.winnerIds,
    this.miss,
    this.examples = const [],
  });

  final int roundNo;
  final String questionId;
  final EntityRef seed;
  final List<OneTwoReturn> chain;
  final OneTwoEndReason endReason;

  /// Empty when nobody won the rally.
  final List<String> winnerIds;
  final OneTwoMiss? miss;
  final List<EntityRef> examples;

  /// The name the missed pass was about: the last return, or the seed.
  EntityRef get lastBall => chain.isEmpty ? seed : chain.last.entity;
}

/// Reads the reveal of a `ONE_TWO` rally, or null for another game's reveal.
OneTwoReveal? tryReadOneTwoReveal(RoundEnded ended) {
  final json = ended.reveal;
  if (!json.containsKey('seed') ||
      !json.containsKey('chain') ||
      !json.containsKey('endReason')) {
    return null;
  }
  final reveal = JsonObjectReader(json, 'one-two reveal');
  final miss = reveal.readOptionalObject('missed');
  return OneTwoReveal(
    roundNo: ended.roundNo,
    questionId: ended.questionId,
    seed: readEntityRef(reveal.readObject('seed')),
    chain: [
      for (final link in reveal.readObjectList('chain'))
        OneTwoReturn(
          entity: readEntityRef(link.readObject('entity')),
          passType: link.readString('passType'),
          returnedBy: link.readString('returnedBy'),
          evidence: link.readString('evidence'),
        ),
    ],
    endReason: switch (reveal.readString('endReason')) {
      'DEAD_END' => OneTwoEndReason.deadEnd,
      'MAX_PASSES' => OneTwoEndReason.maxPasses,
      'FORFEIT' => OneTwoEndReason.forfeit,
      _ => OneTwoEndReason.missed,
    },
    winnerIds: ended.winnerParticipantIds,
    miss: switch (miss) {
      final miss? => OneTwoMiss(
        participantId: miss.readString('participantId'),
        reason: miss.readString('reason'),
        passType: miss.readString('passType'),
      ),
      null => null,
    },
    examples: [
      for (final name in reveal.readObjectList('examples')) readEntityRef(name),
    ],
  );
}
