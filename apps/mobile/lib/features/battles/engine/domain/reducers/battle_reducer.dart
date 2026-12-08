/// The battle state after each server event, in `seq` order (`WEBSOCKET.md` §2): pure.
library;

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/models/rock_paper_scissors.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_hold_reducer.dart';

BattleState createBattleStateFromFound(BattleFound found) => BattleState(
  battleId: found.battleId!,
  gameType: found.gameType,
  isRoomBattle: found.isRoomBattle,
  players: found.players,
  youParticipantId: found.youParticipantId,
  publicConfig: found.publicConfig,
  segments: found.segments,
  phase: BattlePhase.waitingReady,
  readyDeadlineAt: found.readyDeadlineAt,
  scores: {for (final player in found.players) player.participantId: 0},
  lastSeq: found.seq!,
);

/// Applies one server event. Events of another battle and repeated `seq`s are ignored; a
/// gap marks the state [BattleState.needsResync] instead of applying a later event to a
/// state that missed an earlier one.
BattleState applyBattleEvent(BattleState state, BattleServerEvent event) {
  final seq = event.seq;
  if (event.battleId != state.battleId || seq == null) return state;
  if (state.needsResync || seq <= state.lastSeq) return state;
  if (seq > state.lastSeq + 1) return state.copyWith(needsResync: true);

  final next = applyHoldOf(_applyInOrder(state, event), event);
  return next.copyWith(lastSeq: seq);
}

BattleState _applyInOrder(BattleState state, BattleServerEvent event) {
  final round = state.currentRound;
  if (event is GameRoundEvent) {
    final next = event.applyTo(round, _contextOf(state));
    if (event is GameRoundStarted) {
      return state.copyWith(
        phase: BattlePhase.inProgress,
        firstMoverDuel: () => null,
        firstMoverParticipantId: event is GameRoundStartedWithFirstMover
            ? event.firstMoverParticipantId
            : null,
        currentRound: () => next,
        roundsStartedInSegment: state.roundsStartedInSegment + 1,
      );
    }
    return identical(next, round)
        ? state
        : state.copyWith(currentRound: () => next);
  }
  switch (event) {
    case BattleStarted(:final players):
      return state.copyWith(phase: BattlePhase.inProgress, players: players);
    case SegmentStarted():
      // A new game: its own rules and its own first mover. The previous game's last round is
      // over, so no round shows until this game's first `round:start`.
      return state.copyWith(
        gameType: event.gameType,
        publicConfig: event.publicConfig,
        currentSegmentNo: event.segmentNo,
        roundsStartedInSegment: 0,
        firstMoverDuel: () => null,
        currentRound: () => null,
      );
    case SegmentEnded():
      return state.copyWith(
        segments: [
          for (final segment in state.segments)
            segment.segmentNo == event.segmentNo
                ? segment.copyWith(results: event.results)
                : segment,
        ],
      );
    case BattleCancelled(:final reason):
      return state.copyWith(
        phase: BattlePhase.cancelled,
        cancellationReason: reason,
        currentRound: () => null,
      );
    case RockPaperScissorsStarted():
      return state.copyWith(
        phase: BattlePhase.pickingFirst,
        firstMoverDuel: () => FirstMoverDuel(
          attempt: event.attempt,
          pickDeadlineAt: event.pickDeadlineAt,
          results: state.firstMoverDuel?.results ?? const [],
        ),
      );
    case RockPaperScissorsResult():
      final duel =
          state.firstMoverDuel ?? FirstMoverDuel(attempt: event.attempt);
      return state.copyWith(
        firstMoverDuel: () => duel.copyWith(
          pickDeadlineAt: () => null,
          results: [
            ...duel.results,
            RockPaperScissorsAttemptResult(
              attempt: event.attempt,
              picks: event.picks,
              winnerId: event.winnerId,
            ),
          ],
        ),
        firstMoverParticipantId: event.winnerId,
      );
    case RoundEnded():
      return state.copyWith(
        scores: {
          ...state.scores,
          for (final score in event.scores) score.participantId: score.score,
        },
        finishedRounds: [...state.finishedRounds, event],
        currentRound: () => null,
      );
    case PlayerDisconnected():
      return state.copyWith(
        disconnectedUntil: {
          ...state.disconnectedUntil,
          event.participantId: event.graceUntil,
        },
      );
    case PlayerReconnected():
      return state.copyWith(
        disconnectedUntil: {...state.disconnectedUntil}
          ..remove(event.participantId),
      );
    case PlayerForfeited():
      return state.copyWith(
        players: [
          for (final player in state.players)
            player.participantId == event.participantId
                ? BattlePlayer(
                    participantId: player.participantId,
                    kind: player.kind,
                    seat: player.seat,
                    displayName: player.displayName,
                    userId: player.userId,
                    avatarUrl: player.avatarUrl,
                    hasForfeited: true,
                  )
                : player,
        ],
        disconnectedUntil: {...state.disconnectedUntil}
          ..remove(event.participantId),
      );
    case BattleCompleted():
      return state.copyWith(
        phase: BattlePhase.completed,
        completion: event,
        currentRound: () => null,
      );
    // A round event for another kind of round, a repeated battle:found, an unknown event:
    // nothing to change, but the seq still counts.
    default:
      return state;
  }
}

/// What a game's reducer may know about the battle (ADR-0028).
RoundContext _contextOf(BattleState state) => RoundContext(
  youParticipantId: state.youParticipantId,
  participantIds: [for (final player in state.players) player.participantId],
  activeParticipantIds: [
    for (final player in state.players)
      if (!player.hasForfeited) player.participantId,
  ],
);

/// A battle known only by its id, for example after an app restart (`GET /v1/me/play-state`).
/// Everything else comes from the first snapshot, so it starts out waiting for one.
BattleState createBattleStateToResume(String battleId) => BattleState(
  battleId: battleId,
  gameType: GameType.unknown,
  isRoomBattle: false,
  players: const [],
  youParticipantId: '',
  publicConfig: const {},
  phase: BattlePhase.inProgress,
  lastSeq: 0,
  needsResync: true,
);
