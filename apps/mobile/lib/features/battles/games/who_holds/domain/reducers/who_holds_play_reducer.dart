import 'package:the_game/features/battles/games/who_holds/domain/events/who_holds_events.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';

WhoHoldsRound applyWhoHoldsFlip(
  WhoHoldsRound round,
  WhoHoldsTileFlipped event,
) {
  final card = round.cards[event.participantId];
  if (card == null || card.cardNo != event.cardNo) {
    return round.copyWith(nextFlipAt: event.nextFlipAt);
  }
  final updatedTiles = _openTile(
    card.tiles,
    event.tileIndex,
    event.axis,
    event.value,
  );
  final nextMyCard = round.myCard?.cardNo == event.cardNo
      ? round.myCard!.copyWith(
          tiles: _openTile(
            round.myCard!.tiles,
            event.tileIndex,
            event.axis,
            event.value,
          ),
        )
      : round.myCard;
  return round.copyWith(
    nextFlipAt: event.nextFlipAt,
    cards: {
      ...round.cards,
      event.participantId: card.copyWith(tiles: updatedTiles),
    },
    myCard: nextMyCard,
  );
}

List<WhoHoldsTile> _openTile(
  List<WhoHoldsTile> tiles,
  int index,
  WhoHoldsTileAxis axis,
  WhoHoldsTileValue value,
) => [
  for (final (i, tile) in tiles.indexed)
    if (i == index)
      tile.copyWith(axis: axis, isOpen: true, value: value)
    else
      tile,
];

WhoHoldsRound applyWhoHoldsNamed(
  WhoHoldsRound round,
  WhoHoldsCardNamed event,
  String youId,
) {
  final removed = round.cards[event.participantId];
  final nextCards = {...round.cards}..remove(event.participantId);
  final nextCaught = {
    ...round.recentCaught,
    if (removed != null)
      event.participantId: WhoHoldsCaughtCard(
        card: removed,
        guesserId: event.guesserId,
        entityName: event.entityName,
        points: event.points,
      ),
  };
  final isMine = event.participantId == youId;
  return round.copyWith(
    cards: nextCards,
    recentCaught: nextCaught,
    seats: _applyCounts(round.seats, event.counts),
    myCard: isMine ? null : round.myCard,
    lastNotice: WhoHoldsNotice(
      kind: isMine ? WhoHoldsNoticeKind.caught : WhoHoldsNoticeKind.right,
      guesserId: event.guesserId,
      participantId: event.participantId,
      entityName: event.entityName,
      cardNo: event.cardNo,
      openTiles: event.openTiles,
      points: event.points,
    ),
  );
}

WhoHoldsRound applyWhoHoldsMissed(
  WhoHoldsRound round,
  WhoHoldsGuessMissed event,
) => round.copyWith(
  lastNotice: WhoHoldsNotice(
    kind: WhoHoldsNoticeKind.missed,
    guesserId: event.guesserId,
    participantId: event.participantId,
    cardNo: event.cardNo,
  ),
);

WhoHoldsRound applyWhoHoldsSurvived(
  WhoHoldsRound round,
  WhoHoldsCardSurvived event,
  String youId,
) {
  final nextCards = {...round.cards}..remove(event.participantId);
  return round.copyWith(
    cards: nextCards,
    seats: _applyCounts(round.seats, event.counts),
    myCard: event.participantId == youId ? null : round.myCard,
    lastNotice: WhoHoldsNotice(
      kind: WhoHoldsNoticeKind.survived,
      participantId: event.participantId,
      entityName: event.entityName,
      cardNo: event.cardNo,
      points: event.points,
    ),
  );
}

WhoHoldsRound applyWhoHoldsStar(WhoHoldsRound round, WhoHoldsStarEarned event) {
  final updated = _applyCounts(round.seats, event.counts);
  final winner =
      updated[event.participantId] ??
      WhoHoldsSeat(participantId: event.participantId);
  return round.copyWith(
    seats: {
      ...updated,
      event.participantId: winner.copyWith(stars: event.stars),
    },
    starMoment: WhoHoldsStarMoment(
      participantId: event.participantId,
      stars: event.stars,
      lastEntityName: round.lastNotice?.entityName,
      lastOpenTiles: round.lastNotice?.openTiles,
    ),
    lastNotice: WhoHoldsNotice(
      kind: WhoHoldsNoticeKind.star,
      participantId: event.participantId,
      stars: event.stars,
    ),
  );
}

WhoHoldsRound applyWhoHoldsLeft(WhoHoldsRound round, WhoHoldsPlayerLeft event) {
  final nextCards = {...round.cards}..remove(event.participantId);
  final nextCaught = {...round.recentCaught}..remove(event.participantId);
  return round.copyWith(
    cards: nextCards,
    recentCaught: nextCaught,
    seats: {
      ...round.seats,
      event.participantId: round
          .seatOf(event.participantId)
          .copyWith(state: WhoHoldsSeatState.left),
    },
    lastNotice: WhoHoldsNotice(
      kind: WhoHoldsNoticeKind.left,
      participantId: event.participantId,
      entityName: event.entityName,
      cardNo: event.cardNo,
    ),
  );
}

Map<String, WhoHoldsSeat> _applyCounts(
  Map<String, WhoHoldsSeat> seats,
  Map<String, int> counts,
) => {
  for (final entry in seats.entries)
    entry.key: counts.containsKey(entry.key)
        ? entry.value.copyWith(count: counts[entry.key]!)
        : entry.value,
};
