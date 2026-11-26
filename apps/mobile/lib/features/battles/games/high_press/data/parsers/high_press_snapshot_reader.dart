import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/high_press/data/parsers/press_card_reader.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/high_press_round.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';

/// Before the round starts the server sends only the base card. Later it sends the stack, the pot
/// ladder (cut at the maximum depth), whose turn it is with what they may do, the dealt cards only
/// to the player on turn, the proof once called, and one `deadline` for the turn or the proof.
HighPressRound readHighPressSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final roundNo = round.readInt('roundNo');
  final base = readPressCard(round.readObject('base'));
  if (!round.json.containsKey('stack')) {
    return HighPressRound(
      roundNo: roundNo,
      base: base,
      stack: [StackedPressCard(card: base)],
    );
  }
  final pots = round.readIntList('pots');
  final phase = switch (round.readString('phase')) {
    'PROVING' => HighPressPhase.proving,
    'CLOSED' => HighPressPhase.closed,
    _ => HighPressPhase.turn,
  };
  final deadline = round.readOptionalTimestamp('deadline');
  return HighPressRound(
    roundNo: roundNo,
    base: base,
    pots: pots,
    maxDepth: pots.length,
    stack: [
      for (final card in round.readObjectList('stack'))
        StackedPressCard(
          card: readPressCard(card.readObject('card')),
          addedBy: card.readOptionalString('addedBy'),
        ),
    ],
    pot: round.readInt('pot'),
    phase: phase,
    turnParticipantId: round.readOptionalString('turnOf'),
    turnDeadlineAt: phase == HighPressPhase.turn ? deadline : null,
    yourCards: readDealtPressCards(round),
    canStack: round.readBool('canStack'),
    canChallenge: round.readBool('canChallenge'),
    canClaim: round.readBool('canClaim'),
    claimsLeft: readIntMap(round.readObject('claimsLeft')),
    burned: [
      for (final name in round.readObjectList('burned')) readEntityRef(name),
    ],
    proof: switch (round.readOptionalObject('proof')) {
      final proof? => HighPressProof(
        kind: findPressProofKindByCode(proof.readString('kind')),
        callerId: proof.readString('callerId'),
        proverId: proof.readString('proverId'),
      ),
      null => null,
    },
    proveDeadlineAt: phase == HighPressPhase.proving ? deadline : null,
  );
}
