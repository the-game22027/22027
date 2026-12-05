import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_cell.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_round.dart';
import 'package:the_game/features/battles/games/siege/domain/reducers/siege_reducer.dart';

/// Every `SIEGE` event; each applies itself through [applySiegeEvent].
sealed class SiegeEvent extends GameRoundEvent {
  const SiegeEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applySiegeEvent(round, this, context);
}

/// `round:start` of a `SIEGE` board (`WEBSOCKET.md` §4.3).
class SiegeRoundStarted extends SiegeEvent
    implements GameRoundStartedWithFirstMover {
  const SiegeRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.board,
    required this.positions,
    required this.firstMoverId,
  });

  final int roundNo;
  final SiegeBoard board;
  final Map<String, SiegeCoord> positions;
  final String firstMoverId;

  @override
  String get firstMoverParticipantId => firstMoverId;
}

/// `siege:turn`: whose turn it is, the deadline, and their open orthogonal neighbours.
class SiegeTurnStarted extends SiegeEvent {
  const SiegeTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.turnNo,
    required this.participantId,
    required this.turnDeadlineAt,
    required this.reachable,
  });

  final int roundNo;
  final int turnNo;
  final String participantId;
  final DateTime turnDeadlineAt;
  final List<SiegeCoord> reachable;
}

/// `siege:moved`: right unused player moved the piece from [from] to [to], closing [from].
class SiegeMoved extends SiegeEvent {
  const SiegeMoved({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.turnNo,
    required this.participantId,
    required this.from,
    required this.to,
    required this.answer,
  });

  final int roundNo;
  final int turnNo;
  final String participantId;
  final SiegeCoord from;
  final SiegeCoord to;
  final EntityRef answer;
}

/// `siege:missed`: wrong answer, already-used player, or timeout burned [cell].
class SiegeMissed extends SiegeEvent {
  const SiegeMissed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.turnNo,
    required this.participantId,
    required this.cell,
    required this.reason,
    this.text,
    this.usedName,
  });

  final int roundNo;
  final int turnNo;
  final String participantId;
  final SiegeCoord cell;
  final SiegeMissReason reason;
  final String? text;
  final String? usedName;
}
