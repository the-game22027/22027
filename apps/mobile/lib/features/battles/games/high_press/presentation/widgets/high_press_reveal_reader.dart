import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';

/// One card check in a `HIGH_PRESS` reveal (`08 §20.3`).
class HighPressCardCheck {
  const HighPressCardCheck({
    required this.card,
    required this.addedBy,
    this.fits,
    this.evidence,
  });

  final PressCard card;
  final String? addedBy;

  /// Null on `TURN_TIMEOUT` when no player was named.
  final bool? fits;
  final String? evidence;
}

/// Parsed `round:result` reveal of a `HIGH_PRESS` round (`WEBSOCKET.md` §4.3).
class HighPressRevealedRound {
  const HighPressRevealedRound({
    required this.roundNo,
    required this.outcome,
    required this.pot,
    required this.didIWin,
    required this.checks,
    required this.examples,
    this.proofKind,
    this.proverId,
    this.proofResult,
    this.namedPlayer,
  });

  final int roundNo;
  final String outcome;
  final int pot;
  final bool didIWin;
  final PressProofKind? proofKind;
  final String? proverId;
  final String? proofResult;
  final EntityRef? namedPlayer;
  final List<HighPressCardCheck> checks;
  final List<EntityRef> examples;
}

PressCardGroup _readGroup(String code) => switch (code) {
  'ORIGIN' => PressCardGroup.origin,
  'POSITION' => PressCardGroup.position,
  'ERA' => PressCardGroup.era,
  'CLUB' => PressCardGroup.club,
  'LEAGUE' => PressCardGroup.league,
  'HONOUR' => PressCardGroup.honour,
  _ => PressCardGroup.unknown,
};

/// Parses a `RoundEnded` event into a [HighPressRevealedRound] when it holds `HIGH_PRESS` reveal fields.
HighPressRevealedRound? tryReadHighPressReveal({
  required RoundEnded ended,
  required String youId,
}) {
  if (!ended.reveal.containsKey('outcome') ||
      !ended.reveal.containsKey('stack')) {
    return null;
  }
  final reader = JsonObjectReader(ended.reveal, 'high_press reveal');
  final outcome = reader.readString('outcome');
  final pot = reader.readOptionalInt('pot') ?? 0;
  final stackItems = reader.readObjectList('stack');
  final proofObj = reader.readOptionalObject('proof');
  final entityObj = proofObj?.readOptionalObject('entity');
  final checkMap = <String, ({bool fits, String? evidence})>{};
  if (reader.json.containsKey('checks')) {
    for (final c in reader.readObjectList('checks')) {
      checkMap[c.readString('cardId')] = (
        fits: c.readBool('fits'),
        evidence: c.readOptionalString('evidence'),
      );
    }
  }
  final checks = <HighPressCardCheck>[];
  for (final item in stackItems) {
    final cardObj = item.readObject('card');
    final card = PressCard(
      cardId: cardObj.readString('cardId'),
      group: _readGroup(cardObj.readString('group')),
      label: cardObj.readString('label'),
    );
    final check = checkMap[card.cardId];
    checks.add(
      HighPressCardCheck(
        card: card,
        addedBy: item.readOptionalString('addedBy'),
        fits: check?.fits,
        evidence: check?.evidence,
      ),
    );
  }
  final examples = reader.json.containsKey('examples')
      ? [for (final ex in reader.readObjectList('examples')) readEntityRef(ex)]
      : const <EntityRef>[];
  return HighPressRevealedRound(
    roundNo: ended.roundNo,
    outcome: outcome,
    pot: pot,
    didIWin: ended.winnerParticipantIds.contains(youId),
    proofKind: proofObj?.readOptionalString('kind') == 'CLAIM'
        ? PressProofKind.claim
        : proofObj != null
        ? PressProofKind.challenge
        : null,
    proverId: proofObj?.readOptionalString('proverId'),
    proofResult: proofObj?.readOptionalString('result'),
    namedPlayer: entityObj == null ? null : readEntityRef(entityObj),
    checks: checks,
    examples: examples,
  );
}
