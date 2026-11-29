enum BattlePlayerKind { human, bot, unknown }

class BattlePlayer {
  const BattlePlayer({
    required this.participantId,
    required this.kind,
    required this.seat,
    required this.displayName,
    this.userId,
    this.avatarUrl,
    this.hasForfeited = false,
  });

  /// Stable inside the battle: events name players by it, not by user id.
  final String participantId;
  final BattlePlayerKind kind;
  final int seat;

  /// The human's display name, or the bot's (bots are always labeled, DEC-40).
  final String displayName;
  final String? userId;
  final String? avatarUrl;
  final bool hasForfeited;
}
