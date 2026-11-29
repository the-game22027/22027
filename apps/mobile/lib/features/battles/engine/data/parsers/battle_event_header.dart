/// The envelope fields every battle event shares, passed to each game's parser.
class BattleEventHeader {
  const BattleEventHeader({
    required this.serverTime,
    required this.battleId,
    required this.seq,
  });

  final DateTime serverTime;
  final String battleId;
  final int seq;
}
