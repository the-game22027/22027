/// Events between the start and the end of a battle that are not one game's: segments,
/// rock-paper-scissors, round results and players leaving or coming back.
library;

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/rock_paper_scissors.dart';

/// `segment:start`: the next game of the battle begins, with its own rules (`08` §19.1).
class SegmentStarted extends BattleServerEvent {
  const SegmentStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.segmentNo,
    required this.gameType,
    required this.roundCount,
    required this.firstRoundNo,
    required this.publicConfig,
  });

  final int segmentNo;
  final GameType gameType;
  final int roundCount;
  final int firstRoundNo;

  /// This segment's public rules, like `battle:found`'s `config`.
  final Map<String, Object?> publicConfig;
}

/// `segment:end`: each player's places in the game just played (`08` §19.2).
class SegmentEnded extends BattleServerEvent {
  const SegmentEnded({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.segmentNo,
    required this.results,
  });

  final int segmentNo;
  final List<SegmentResult> results;
}

/// `battle:rps-start`: a new rock-paper-scissors attempt decides who moves first (`08` §9.1).
class RockPaperScissorsStarted extends BattleServerEvent {
  const RockPaperScissorsStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.attempt,
    required this.pickDeadlineAt,
  });

  final int attempt;
  final DateTime pickDeadlineAt;
}

/// `battle:rps-result`: both throws of one attempt, revealed together.
class RockPaperScissorsResult extends BattleServerEvent {
  const RockPaperScissorsResult({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.attempt,
    required this.picks,
    this.winnerId,
    this.decidedBy,
  });

  final int attempt;
  final List<RockPaperScissorsPick> picks;

  /// Null for a tie: another attempt follows.
  final String? winnerId;

  /// `RPS`, or `DRAW` when every attempt was a tie and the server drew the winner.
  final String? decidedBy;
}

class RoundEnded extends BattleServerEvent {
  const RoundEnded({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.questionId,
    required this.winnerParticipantIds,
    required this.reveal,
    required this.pointsByParticipant,
    required this.scores,
  });

  final int roundNo;

  /// What a report of this round's question names (`POST /v1/questions/{questionId}/reports`,
  /// `08` §5.7). The server sends it only once the round is over.
  final String questionId;

  /// Empty when nobody won (or a grid draw).
  final List<String> winnerParticipantIds;

  /// The round's solution, shaped by game type (`WEBSOCKET.md` §4.3); kept as JSON until a
  /// screen needs a typed form.
  final Map<String, Object?> reveal;
  final Map<String, int> pointsByParticipant;
  final List<ParticipantScore> scores;
}

class PlayerDisconnected extends BattleServerEvent {
  const PlayerDisconnected({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.participantId,
    required this.graceUntil,
  });

  final String participantId;
  final DateTime graceUntil;
}

class PlayerReconnected extends BattleServerEvent {
  const PlayerReconnected({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.participantId,
  });

  final String participantId;
}

class PlayerForfeited extends BattleServerEvent {
  const PlayerForfeited({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.participantId,
    required this.reason,
  });

  final String participantId;

  /// `GRACE_EXPIRED`, `FORFEIT` or `NOT_READY`.
  final String reason;
}
