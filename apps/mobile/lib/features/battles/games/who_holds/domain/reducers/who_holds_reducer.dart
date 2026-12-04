import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/who_holds/domain/events/who_holds_events.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/domain/reducers/who_holds_play_reducer.dart';

/// Pure reducer for `WHO_HOLDS` events (`08` §24).
CurrentRound? applyWhoHoldsEvent(
  CurrentRound? current,
  WhoHoldsEvent event,
  RoundContext context,
) {
  if (event is WhoHoldsRoundStarted) {
    return WhoHoldsRound(
      roundNo: event.roundNo,
      phase: event.phase,
      hostParticipantId: event.hostParticipantId,
      pickDeadlineAt: event.pickDeadlineAt,
      flipMs: event.flipMs,
      starAt: event.starAt,
      wrongLockMs: event.wrongLockMs,
      seatOrder: [for (final seat in event.seats) seat.participantId],
      seats: {for (final seat in event.seats) seat.participantId: seat},
    );
  }
  if (current is! WhoHoldsRound) return current;

  return switch (event) {
    WhoHoldsRoundStarted() => current,
    WhoHoldsConditionsReceived() =>
      event.roundNo != current.roundNo
          ? current
          : _applyConditions(current, event),
    WhoHoldsSeatChanged() =>
      event.roundNo != current.roundNo ? current : _applySeat(current, event),
    WhoHoldsCardPlaced() =>
      event.roundNo != current.roundNo
          ? current
          : _applyCard(current, event, context.youParticipantId),
    WhoHoldsStarted() =>
      event.roundNo != current.roundNo
          ? current
          : _applyStarted(current, event),
    WhoHoldsTileFlipped() =>
      event.roundNo != current.roundNo
          ? current
          : applyWhoHoldsFlip(current, event),
    WhoHoldsCardNamed() =>
      event.roundNo != current.roundNo
          ? current
          : applyWhoHoldsNamed(current, event, context.youParticipantId),
    WhoHoldsGuessMissed() =>
      event.roundNo != current.roundNo
          ? current
          : applyWhoHoldsMissed(current, event),
    WhoHoldsCardSurvived() =>
      event.roundNo != current.roundNo
          ? current
          : applyWhoHoldsSurvived(current, event, context.youParticipantId),
    WhoHoldsStarEarned() =>
      event.roundNo != current.roundNo
          ? current
          : applyWhoHoldsStar(current, event),
    WhoHoldsPlayerLeft() =>
      event.roundNo != current.roundNo
          ? current
          : applyWhoHoldsLeft(current, event),
  };
}

WhoHoldsRound _applyConditions(
  WhoHoldsRound round,
  WhoHoldsConditionsReceived event,
) => round.copyWith(
  pendingConditions: event.pending,
  repickDeadlineAt: event.pending.isRepick ? event.pending.deadlineAt : null,
  chooseDeadlineAt: null,
);

WhoHoldsRound _applySeat(WhoHoldsRound round, WhoHoldsSeatChanged event) {
  final prev = round.seatOf(event.participantId);
  return round.copyWith(
    seats: {
      ...round.seats,
      event.participantId: prev.copyWith(state: event.state),
    },
    seatOrder: round.seatOrder.contains(event.participantId)
        ? round.seatOrder
        : [...round.seatOrder, event.participantId],
  );
}

WhoHoldsRound _applyCard(
  WhoHoldsRound round,
  WhoHoldsCardPlaced event,
  String youId,
) {
  final card = event.card;
  final isMine = card.participantId == youId;
  final nextCaught = {...round.recentCaught}..remove(card.participantId);
  final nextSeatState = round.phase == WhoHoldsPhase.playing
      ? WhoHoldsSeatState.onTable
      : WhoHoldsSeatState.ready;
  return round.copyWith(
    cards: {...round.cards, card.participantId: card},
    recentCaught: nextCaught,
    seats: {
      ...round.seats,
      card.participantId: round
          .seatOf(card.participantId)
          .copyWith(state: nextSeatState),
    },
    myCard: isMine
        ? WhoHoldsMyCard(
            cardNo: card.cardNo,
            entityName: card.entityName ?? round.myCard?.entityName ?? '',
            facts: card.tiles.take(6).toList(),
            shown: card.shown,
            hidden: card.hidden,
            tiles: card.tiles,
            isAuto: card.isAuto,
          )
        : round.myCard,
    pendingConditions: isMine ? null : round.pendingConditions,
    chooseDeadlineAt: isMine ? null : round.chooseDeadlineAt,
    repickDeadlineAt: isMine ? null : round.repickDeadlineAt,
  );
}

WhoHoldsRound _applyStarted(WhoHoldsRound round, WhoHoldsStarted event) =>
    round.copyWith(
      phase: WhoHoldsPhase.playing,
      nextFlipAt: event.nextFlipAt,
      chooseDeadlineAt: null,
      seats: {
        for (final entry in round.seats.entries)
          entry.key: entry.value.state == WhoHoldsSeatState.ready
              ? entry.value.copyWith(state: WhoHoldsSeatState.onTable)
              : entry.value,
      },
    );
