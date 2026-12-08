import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card_reader.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_reveal.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';

/// Reads the reveal of a `FORGED` round, or null for another game's reveal (its `cards` have no
/// `investigatorId`).
ForgedReveal? tryReadForgedReveal(RoundEnded ended) {
  final cards = ended.reveal['cards'];
  if (cards is! List) return null;
  final isForfeit = ended.reveal['outcome'] == 'FORFEIT';
  if (cards.isEmpty && !isForfeit) return null;
  if (cards.isNotEmpty &&
      !(cards.first is Map &&
          (cards.first as Map).containsKey('investigatorId'))) {
    return null;
  }
  final reveal = JsonObjectReader(ended.reveal, 'forged reveal');
  return ForgedReveal(
    roundNo: ended.roundNo,
    isForfeit: isForfeit,
    cards: [
      for (final card in reveal.readObjectList('cards'))
        if (card.readOptionalObject('card') case final trueCard?)
          ForgedRevealCard(
            investigatorId: card.readString('investigatorId'),
            forgerId: card.readString('forgerId'),
            card: readForgedCard(trueCard),
            lie: _readLie(card.readOptionalObject('forged')),
            verdict: _readVerdict(card.readObject('verdict')),
            outcome: switch (card.readString('outcome')) {
              'FOUND_AND_NAMED' => ForgedOutcome.foundAndNamed,
              'FOUND_ONLY' => ForgedOutcome.foundOnly,
              'CLEAN_CALLED' => ForgedOutcome.cleanCalled,
              _ => ForgedOutcome.fooled,
            },
            pointsByParticipant: {
              for (final MapEntry(:key, :value)
                  in card.readObject('points').json.entries)
                if (value is num) key: value.toInt(),
            },
          ),
    ],
  );
}

ForgedLie? _readLie(JsonObjectReader? forged) {
  if (forged == null || (forged.readOptionalBool('clean') ?? false)) {
    return null;
  }
  return ForgedLie(
    slotId: forged.readString('slotId'),
    part: findForgedPartByCode(forged.readString('part')),
    lie: readEntityRef(forged.readObject('lie')),
    truth: switch (forged.readOptionalObject('truth')) {
      final truth? => readEntityRef(truth),
      null => null,
    },
    isAuto: forged.readOptionalBool('auto') ?? false,
  );
}

ForgedVerdict _readVerdict(JsonObjectReader verdict) => ForgedVerdict(
  kind: switch (verdict.readString('kind')) {
    'ACCUSE' => ForgedVerdictKind.accuse,
    'CLEAN' => ForgedVerdictKind.clean,
    _ => null,
  },
  slotId: verdict.readOptionalString('slotId'),
  truth: switch (verdict.readOptionalObject('truth')) {
    final truth? => readEntityRef(truth),
    null => null,
  },
);
