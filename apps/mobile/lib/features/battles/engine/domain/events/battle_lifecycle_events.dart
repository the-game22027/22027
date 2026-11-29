/// Events that open and close a battle (`WEBSOCKET.md` §4).
library;

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';

class BattleFound extends BattleServerEvent {
  const BattleFound({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.gameType,
    required this.isRoomBattle,
    required this.players,
    required this.youParticipantId,
    required this.publicConfig,
    required this.readyDeadlineAt,
    this.segments = const [],
  });

  /// The first segment's game.
  final GameType gameType;

  /// Every game of the battle in order; empty from a server before segments.
  final List<BattleSegment> segments;
  final bool isRoomBattle;
  final List<BattlePlayer> players;
  final String youParticipantId;

  /// The game type's public rules (round count, timers); values stay open (DEC-31..44).
  final Map<String, Object?> publicConfig;
  final DateTime readyDeadlineAt;
}

class BattleCancelled extends BattleServerEvent {
  const BattleCancelled({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.reason,
  });

  /// `READY_TIMEOUT`, `PLAYER_LEFT` or `SERVER`.
  final String reason;
}

class BattleStarted extends BattleServerEvent {
  const BattleStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.startedAt,
    required this.players,
  });

  final DateTime startedAt;
  final List<BattlePlayer> players;
}

class BattleCompleted extends BattleServerEvent {
  const BattleCompleted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.endReason,
    required this.placements,
    required this.arePointsPending,
    this.yourPlacement,
    this.yourOutcome,
    this.yourScore,
    this.yourPoints,
  });

  /// `COMPLETED`, `FORFEIT` or `ABANDONED` (no placements).
  final String endReason;
  final int? yourPlacement;
  final BattleOutcome? yourOutcome;
  final int? yourScore;

  /// What this battle adds to the player's `BATTLES` leaderboards (`08` §6.1). They show it
  /// later, while [arePointsPending].
  final int? yourPoints;
  final List<ParticipantPlacement> placements;

  /// Ledger points arrive later; false when this mode earns none (DEC-41).
  final bool arePointsPending;
}

/// `error`: a protocol problem not tied to an ack, for example `NO_CONTENT`.
class BattleServerError extends BattleServerEvent {
  const BattleServerError({
    required super.serverTime,
    required this.code,
    required this.message,
  });

  final String code;
  final String message;
}

/// An event this app version does not know: ignored, not fatal.
class UnknownBattleEvent extends BattleServerEvent {
  const UnknownBattleEvent({
    required super.serverTime,
    required this.type,
    super.battleId,
    super.seq,
  });

  final String type;
}
