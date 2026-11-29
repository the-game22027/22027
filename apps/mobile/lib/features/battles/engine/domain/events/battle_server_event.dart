/// A server → client event of the `/battles` namespace (`WEBSOCKET.md` §2, §4). Battle events
/// carry [battleId] and [seq]; matchmaking and room events do not.
abstract class BattleServerEvent {
  const BattleServerEvent({required this.serverTime, this.battleId, this.seq});

  final DateTime serverTime;
  final String? battleId;
  final int? seq;
}
