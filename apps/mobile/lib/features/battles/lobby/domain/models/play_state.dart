import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';

/// A matchmaking ticket as REST returns it (`MatchmakingTicket`, API §5).
class MatchmakingTicket {
  const MatchmakingTicket({
    required this.ticketId,
    required this.gameType,
    required this.queuedAt,
    this.botFallbackAt,
  });

  final String ticketId;

  /// Null for the random match, whose games are drawn when it starts (`08` §19.3).
  final GameType? gameType;
  final DateTime queuedAt;
  final DateTime? botFallbackAt;
}

/// What the player is doing right now, read when the app starts or comes back.
class PlayState {
  const PlayState({
    required this.serverTime,
    this.queuedTicket,
    this.battleId,
    this.battleStatus,
    this.room,
  });

  final DateTime serverTime;
  final MatchmakingTicket? queuedTicket;
  final String? battleId;

  /// For example `WAITING_READY` or `IN_PROGRESS`.
  final String? battleStatus;

  /// The private room the player is in, also while it plays a battle.
  final BattleRoom? room;

  bool get isIdle => queuedTicket == null && battleId == null && room == null;
}
