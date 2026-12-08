import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';

/// `battle:hold` (`WEBSOCKET.md` §4): the battle waits for every player's «نكمل».
class BattleHeld extends BattleServerEvent {
  const BattleHeld({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.hold,
  });

  final BattleHold hold;
}
