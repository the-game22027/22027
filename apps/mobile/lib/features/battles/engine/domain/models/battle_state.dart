/// What a battle screen shows, rebuilt from server events only (the server is authoritative,
/// CLAUDE.md §2.6). The reducer and the snapshot reader are pure, so every rule about ordering
/// is tested without a socket.
library;

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/rock_paper_scissors.dart';

enum BattlePhase {
  waitingReady,

  /// Rock-paper-scissors decides who moves first, before round 1 (`08` §9.1).
  pickingFirst,
  inProgress,
  cancelled,
  completed,

  /// The server no longer runs this battle, and the app missed how it ended (for example
  /// the socket was down when `battle:completed` was sent, or the server restarted and
  /// abandoned it). The result is not known here.
  endedWhileAway,
}

class BattleState {
  const BattleState({
    required this.battleId,
    required this.gameType,
    required this.isRoomBattle,
    required this.players,
    required this.youParticipantId,
    required this.publicConfig,
    required this.phase,
    required this.lastSeq,
    this.readyDeadlineAt,
    this.firstMoverDuel,
    this.firstMoverParticipantId,
    this.currentRound,
    this.segments = const [],
    this.currentSegmentNo = 1,
    this.roundsStartedInSegment = 0,
    this.scores = const {},
    this.finishedRounds = const [],
    this.disconnectedUntil = const {},
    this.cancellationReason,
    this.completion,
    this.needsResync = false,
    this.hold,
  });

  final String battleId;

  /// The game being played: it changes at every `segment:start` (`08` §19).
  final GameType gameType;
  final bool isRoomBattle;
  final List<BattlePlayer> players;
  final String youParticipantId;

  /// The current segment's public rules.
  final Map<String, Object?> publicConfig;

  /// Every game of the battle in order, with the results of those already played.
  final List<BattleSegment> segments;
  final int currentSegmentNo;

  /// Rounds started in the current segment: 0 means its intro shows, before its first round.
  final int roundsStartedInSegment;
  final BattlePhase phase;
  final DateTime? readyDeadlineAt;

  /// Set while [BattlePhase.pickingFirst].
  final FirstMoverDuel? firstMoverDuel;

  /// Who moves first in the current round; null for games where everyone plays at once.
  final String? firstMoverParticipantId;
  final CurrentRound? currentRound;

  /// Raw points by participant id over the whole battle. A battle of several games is decided
  /// by place points per segment ([placePointsOf]), not by these.
  final Map<String, int> scores;
  final List<RoundEnded> finishedRounds;

  /// Disconnected players and the end of their grace period.
  final Map<String, DateTime> disconnectedUntil;
  final String? cancellationReason;
  final BattleCompleted? completion;

  /// The last event applied. Events must follow it without a gap (`WEBSOCKET.md` §2).
  final int lastSeq;

  /// An event was missed: send `battle:resync` and apply the snapshot. Events are ignored
  /// until then.
  final bool needsResync;

  /// Between rounds: waiting for every player's «نكمل» (`08` §2.5).
  final BattleHold? hold;

  BattlePlayer? findPlayer(String participantId) => players
      .where((player) => player.participantId == participantId)
      .firstOrNull;

  /// A player's place points over the segments played so far (`08` §19.2).
  int placePointsOf(String participantId) => segments.fold(
    0,
    (sum, segment) =>
        sum +
        (segment.results
                ?.where((line) => line.participantId == participantId)
                .firstOrNull
                ?.placePoints ??
            0),
  );

  bool get isFinished =>
      phase == BattlePhase.completed ||
      phase == BattlePhase.cancelled ||
      phase == BattlePhase.endedWhileAway;

  BattleState copyWith({
    GameType? gameType,
    Map<String, Object?>? publicConfig,
    List<BattleSegment>? segments,
    int? currentSegmentNo,
    int? roundsStartedInSegment,
    List<BattlePlayer>? players,
    BattlePhase? phase,
    FirstMoverDuel? Function()? firstMoverDuel,
    String? firstMoverParticipantId,
    CurrentRound? Function()? currentRound,
    Map<String, int>? scores,
    List<RoundEnded>? finishedRounds,
    Map<String, DateTime>? disconnectedUntil,
    String? cancellationReason,
    BattleCompleted? completion,
    int? lastSeq,
    bool? needsResync,
    BattleHold? Function()? hold,
  }) => BattleState(
    battleId: battleId,
    gameType: gameType ?? this.gameType,
    isRoomBattle: isRoomBattle,
    players: players ?? this.players,
    youParticipantId: youParticipantId,
    publicConfig: publicConfig ?? this.publicConfig,
    segments: segments ?? this.segments,
    currentSegmentNo: currentSegmentNo ?? this.currentSegmentNo,
    roundsStartedInSegment:
        roundsStartedInSegment ?? this.roundsStartedInSegment,
    phase: phase ?? this.phase,
    readyDeadlineAt: readyDeadlineAt,
    firstMoverDuel: firstMoverDuel == null
        ? this.firstMoverDuel
        : firstMoverDuel(),
    firstMoverParticipantId:
        firstMoverParticipantId ?? this.firstMoverParticipantId,
    currentRound: currentRound == null ? this.currentRound : currentRound(),
    scores: scores ?? this.scores,
    finishedRounds: finishedRounds ?? this.finishedRounds,
    disconnectedUntil: disconnectedUntil ?? this.disconnectedUntil,
    cancellationReason: cancellationReason ?? this.cancellationReason,
    completion: completion ?? this.completion,
    lastSeq: lastSeq ?? this.lastSeq,
    needsResync: needsResync ?? this.needsResync,
    hold: hold == null ? this.hold : hold(),
  );
}
