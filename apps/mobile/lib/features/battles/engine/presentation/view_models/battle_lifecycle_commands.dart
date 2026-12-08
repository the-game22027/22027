import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/models/rock_paper_scissors.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_reducer.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/session_command_sending.dart';
import 'package:the_game/features/battles/lobby/domain/events/lobby_events.dart';
import 'package:the_game/features/battles/lobby/domain/models/play_state.dart';

/// The battle's own commands: ready, rock-paper-scissors, forfeit, resync and resume.
mixin BattleLifecycleCommands
    on Notifier<BattleSessionState>, SessionCommandSending {
  /// Set when a battle is resumed from play-state, to find the player's seat in it.
  String? _viewerUserId;

  /// `battle:ready`: this device becomes the one that plays (the active socket).
  Future<BattleCommandResult> markReady() => sendBattleCommand('battle:ready');

  /// Throws in the current rock-paper-scissors attempt. The server keeps it secret until
  /// both players have picked (`08` §9.1).
  Future<BattleCommandResult> pickRockPaperScissors(
    RockPaperScissorsChoice choice,
  ) async {
    final duel = state.battle?.firstMoverDuel;
    if (duel == null) return const BattleCommandRejected('INVALID_STATE');
    final result = await sendBattleCommand('battle:rps-pick', {
      'attempt': duel.attempt,
      'choice': findRockPaperScissorsCode(choice),
    });
    final current = state.battle;
    final currentDuel = current?.firstMoverDuel;
    if (result is BattleCommandAccepted &&
        ref.mounted &&
        current != null &&
        currentDuel?.attempt == duel.attempt) {
      state = state.copyWith(
        battle: () => current.copyWith(
          firstMoverDuel: () =>
              currentDuel!.copyWith(hasPicked: true, myChoice: choice),
        ),
      );
    }
    return result;
  }

  /// `battle:continue` («نكمل», `08` §2.5): ready for the next round. Shown as ready at once;
  /// the server's next `battle:hold` confirms it.
  Future<BattleCommandResult> continueToNextRound() async {
    final result = await sendBattleCommand('battle:continue');
    final current = state.battle;
    final hold = current?.hold;
    if (result is BattleCommandAccepted && ref.mounted && hold != null) {
      state = state.copyWith(
        battle: () => current!.copyWith(
          hold: () => BattleHold(
            nextRoundNo: hold.nextRoundNo,
            deadlineAt: hold.deadlineAt,
            readyParticipantIds: {
              ...hold.readyParticipantIds,
              current.youParticipantId,
            },
          ),
        ),
      );
    }
    return result;
  }

  /// Leaves the battle for good (last place, DEC-33).
  Future<BattleCommandResult> forfeitBattle() =>
      sendBattleCommand('battle:forfeit');

  /// Asks for a snapshot and applies it. Called on a `seq` gap and after a reconnect. The
  /// server refuses with `NOT_PARTICIPANT` once the battle is no longer live (finished or
  /// abandoned while the player was away): the battle then ends here as
  /// [BattlePhase.endedWhileAway] instead of waiting for events that will never come.
  Future<BattleCommandResult> resynchronizeBattle() async {
    final battle = state.battle;
    if (battle == null) {
      return const BattleCommandRejected('NO_BATTLE');
    }
    final result = await sendSessionCommand('battle:resync', {
      'battleId': battle.battleId,
      'lastSeq': battle.lastSeq,
    });
    final current = state.battle;
    if (!ref.mounted ||
        current == null ||
        current.battleId != battle.battleId ||
        current.isFinished) {
      return result;
    }
    switch (result) {
      case BattleCommandAccepted(:final ack):
        state = state.copyWith(
          battle: () => ref.read(battleSnapshotReaderProvider)(
            current,
            ack['snapshot'],
            viewerUserId: _viewerUserId,
          ),
        );
      case BattleCommandRejected(code: 'NOT_PARTICIPANT'):
        state = state.copyWith(
          battle: () => current.copyWith(
            phase: BattlePhase.endedWhileAway,
            currentRound: () => null,
            needsResync: false,
          ),
        );
      case BattleCommandRejected():
        break;
    }
    return result;
  }

  /// After the app starts or comes back: restores the queue ticket or the running battle the
  /// server says the player has (`GET /v1/me/play-state`). A battle is rebuilt from a
  /// snapshot now, or on the next connect when the socket is not up yet.
  Future<PlayState> resumePlayState() async {
    final repository = ref.read(playStateRepositoryProvider);
    final playState = await repository.fetchPlayState();
    if (!ref.mounted) return playState;

    final ticket = playState.queuedTicket;
    state = state.copyWith(
      queuedTicket: () => ticket == null
          ? null
          : MatchmakingQueued(
              serverTime: playState.serverTime,
              ticketId: ticket.ticketId,
              gameType: ticket.gameType,
              queuedAt: ticket.queuedAt,
              botFallbackAt: ticket.botFallbackAt,
            ),
    );

    state = state.copyWith(room: () => playState.room);

    final battleId = playState.battleId;
    if (battleId != null && state.battle?.battleId != battleId) {
      _viewerUserId = await repository.fetchSignedInUserId();
      if (!ref.mounted) return playState;
      state = state.copyWith(battle: () => createBattleStateToResume(battleId));
      await resynchronizeBattle();
    }
    return playState;
  }

  /// Forgets a finished battle once the screen is done with its result.
  void dismissFinishedBattle() {
    if (state.battle?.isFinished ?? false) {
      state = state.copyWith(battle: () => null);
    }
  }
}
