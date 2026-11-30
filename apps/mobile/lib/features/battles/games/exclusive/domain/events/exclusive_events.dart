import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_parts.dart';
import 'package:the_game/features/battles/games/exclusive/domain/reducers/exclusive_reducer.dart';

/// Every `EXCLUSIVE` event; each applies itself through [applyExclusiveEvent]. The reveal is
/// `round:result`, which the engine handles for every game.
sealed class ExclusiveEvent extends GameRoundEvent {
  const ExclusiveEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyExclusiveEvent(round, this, context);
}

/// `round:start` (`WEBSOCKET.md` §4.3): the captain sees the three lists until [pickDeadlineAt].
class ExclusiveRoundStarted extends ExclusiveEvent implements GameRoundStarted {
  const ExclusiveRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.captainId,
    required this.order,
    required this.lists,
    required this.pickDeadlineAt,
  });

  final int roundNo;
  final String captainId;
  final List<String> order;
  final List<ExclusiveListOption> lists;
  final DateTime pickDeadlineAt;
}

/// `exclusive:picked`: the list is chosen and writing starts.
class ExclusiveListPicked extends ExclusiveEvent {
  const ExclusiveListPicked({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.picked,
  });

  final int roundNo;
  final ExclusivePickedList picked;
}

/// `exclusive:progress`: how many slots [participantId] filled and whether they locked.
class ExclusiveProgressed extends ExclusiveEvent {
  const ExclusiveProgressed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.progress,
  });

  final int roundNo;
  final String participantId;
  final ExclusiveProgress progress;
}
