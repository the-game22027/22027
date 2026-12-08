import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';

enum ForgedOutcome { foundAndNamed, foundOnly, fooled, cleanCalled }

/// The lie on one card: [lie] shown on [slotId] instead of [truth]. [isAuto] when the forger's
/// time ran out and the server forged for them.
class ForgedLie {
  const ForgedLie({
    required this.slotId,
    required this.part,
    required this.lie,
    required this.isAuto,
    this.truth,
  });

  final String slotId;
  final ForgedPart part;
  final EntityRef lie;
  final EntityRef? truth;
  final bool isAuto;
}

/// What the investigator said: [kind] null when the time ran out. [truth] is the player the typed
/// name matched, or null (the typed text is never sent).
class ForgedVerdict {
  const ForgedVerdict({this.kind, this.slotId, this.truth});

  final ForgedVerdictKind? kind;
  final String? slotId;
  final EntityRef? truth;
}

/// One card of a round at the reveal: who forged it for whom, the true card, the lie (null: the
/// clean bluff), the verdict and the points.
class ForgedRevealCard {
  const ForgedRevealCard({
    required this.investigatorId,
    required this.forgerId,
    required this.card,
    required this.verdict,
    required this.outcome,
    required this.pointsByParticipant,
    this.lie,
  });

  final String investigatorId;
  final String forgerId;
  final ForgedCard card;
  final ForgedLie? lie;
  final ForgedVerdict verdict;
  final ForgedOutcome outcome;
  final Map<String, int> pointsByParticipant;

  int get investigatorPoints => pointsByParticipant[investigatorId] ?? 0;
  int get forgerPoints => pointsByParticipant[forgerId] ?? 0;
}

/// The reveal of a `FORGED` round (`WEBSOCKET.md` §4.3, `round:result`).
class ForgedReveal {
  const ForgedReveal({
    required this.roundNo,
    required this.cards,
    required this.isForfeit,
  });

  final int roundNo;
  final List<ForgedRevealCard> cards;
  final bool isForfeit;

  ForgedRevealCard? cardInvestigatedBy(String participantId) =>
      cards.where((card) => card.investigatorId == participantId).firstOrNull;
}
