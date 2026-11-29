import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/vault/domain/reducers/vault_reducer.dart';

/// Every `VAULT` event; each applies itself through [applyVaultEvent].
sealed class VaultEvent extends GameRoundEvent {
  const VaultEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyVaultEvent(round, this, context);
}

/// `round:start` of a `VAULT` round: one question per answer slot (`08` §12.1).
class VaultRoundStarted extends VaultEvent implements GameRoundStarted {
  const VaultRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.questions,
    required this.slotCount,
    required this.roundDeadlineAt,
    this.firstLeakAt,
  });

  final int roundNo;

  /// The questions in the viewer's language; question `i` answers slot `i`.
  final List<String> questions;
  final int slotCount;
  final DateTime roundDeadlineAt;

  /// `null` when the round has no leaks.
  final DateTime? firstLeakAt;
}

/// `vault:tried`: a player's wrong try. Only the count: never the answers (`08` §12.2).
class VaultTried extends VaultEvent {
  const VaultTried({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.tries,
  });

  final int roundNo;
  final String participantId;
  final int tries;
}

/// `vault:leak`: one slot's answer revealed to everyone.
class VaultAnswerLeaked extends VaultEvent {
  const VaultAnswerLeaked({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.position,
    required this.answer,
    this.nextLeakAt,
  });

  final int roundNo;

  /// 0-based, in question order.
  final int position;
  final int answer;

  /// `null` after the last leak.
  final DateTime? nextLeakAt;
}
