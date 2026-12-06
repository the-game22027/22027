import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';
import 'package:the_game/features/battles/games/forged/domain/reducers/forged_reducer.dart';

/// Every `FORGED` event; each applies itself through [applyForgedEvent].
sealed class ForgedEvent extends GameRoundEvent {
  const ForgedEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyForgedEvent(round, this, context);
}

/// `round:start` (`08` §26.3): your tools and what each verdict is worth. Both play at once.
class ForgedRoundStarted extends ForgedEvent implements GameRoundStarted {
  const ForgedRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.cleanBluffsLeft,
    required this.lensesLeft,
    required this.pointValues,
  });

  final int roundNo;
  final int cleanBluffsLeft;
  final int lensesLeft;
  final ForgedPointValues pointValues;
}

/// `forged:forge`, to you only: the true card going to your rival and the names you may forge.
class ForgedForgeOpened extends ForgedEvent {
  const ForgedForgeOpened({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.card,
    required this.forgeableSlotIds,
    required this.forgeDeadlineAt,
  });

  final int roundNo;
  final ForgedCard card;
  final List<String> forgeableSlotIds;
  final DateTime forgeDeadlineAt;
}

/// `forged:progress`: who is done in [phase], never what they did.
class ForgedProgressed extends ForgedEvent {
  const ForgedProgressed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.phase,
    required this.doneParticipantIds,
  });

  final int roundNo;
  final ForgedPhase phase;
  final Set<String> doneParticipantIds;
}

/// `forged:investigate`, to you only: the card your rival forged for you.
class ForgedInvestigateOpened extends ForgedEvent {
  const ForgedInvestigateOpened({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.card,
    required this.investigateDeadlineAt,
  });

  final int roundNo;
  final ForgedCard card;
  final DateTime investigateDeadlineAt;
}
