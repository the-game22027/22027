import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/who_holds/data/parsers/who_holds_readers.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_reader.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';

/// Reads `currentRound` of a `battle:snapshot` for `WHO_HOLDS` (`WEBSOCKET.md` §4.3).
WhoHoldsRound readWhoHoldsSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final seats = [
    if (round.json.containsKey('seats'))
      for (final seat in round.readObjectList('seats')) readWhoHoldsSeat(seat),
  ];
  final cards = <String, WhoHoldsCard>{
    if (round.json.containsKey('cards'))
      for (final cardJson in round.readObjectList('cards')) ...{
        cardJson.readString('participantId'): readWhoHoldsCard(cardJson),
      },
  };
  final myCardJson = round.readOptionalObject('myCard');
  final pendingJson = round.readOptionalObject('pendingConditions');
  final revealJson = round.readOptionalObject('reveal');
  final endReason = round.readOptionalString('endReason');
  final myCard = myCardJson == null ? null : readWhoHoldsMyCard(myCardJson);

  // Merge the owner's private tiles & entity into their table card when present.
  if (myCard != null && myCard.cardNo != null && myCard.shown != null) {
    final you = context.youParticipantId;
    final existing = cards[you];
    cards[you] = WhoHoldsCard(
      participantId: you,
      cardNo: myCard.cardNo!,
      shown: myCard.shown!,
      hidden: myCard.hidden,
      entityName: myCard.entityName,
      tiles: myCard.tiles.isNotEmpty
          ? myCard.tiles
          : (existing?.tiles ?? const []),
      isAuto: myCard.isAuto,
    );
  }

  return WhoHoldsRound(
    roundNo: round.readInt('roundNo'),
    phase: findWhoHoldsPhaseByCode(round.readString('phase')),
    hostParticipantId: round.readOptionalString('hostParticipantId'),
    pickDeadlineAt: round.readTimestamp('pickDeadlineAt'),
    chooseDeadlineAt: round.readOptionalTimestamp('chooseDeadlineAt'),
    repickDeadlineAt: round.readOptionalTimestamp('repickDeadlineAt'),
    nextFlipAt: round.readOptionalTimestamp('nextFlipAt'),
    lockedUntil: round.readOptionalTimestamp('lockedUntil'),
    endsAt: round.readOptionalTimestamp('endsAt'),
    flipMs: round.readOptionalInt('flipMs') ?? 5000,
    starAt: round.readOptionalInt('starAt') ?? 15,
    wrongLockMs: round.readOptionalInt('wrongLockMs') ?? 4000,
    seatOrder: [for (final seat in seats) seat.participantId],
    seats: {for (final seat in seats) seat.participantId: seat},
    cards: cards,
    myCard: myCard,
    pendingConditions: pendingJson == null
        ? null
        : readWhoHoldsPendingConditions(pendingJson),
    endReason: endReason,
    endSummary: revealJson == null
        ? null
        : readWhoHoldsEndSummary(revealJson.json, endReason: endReason),
  );
}
