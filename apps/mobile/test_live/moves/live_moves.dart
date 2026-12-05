import '../support/game_types.dart';
import 'auction_moves.dart';
import 'bridge_moves.dart';
import 'first_mover_moves.dart';
import 'grid_moves.dart';
import 'hex_moves.dart';
import 'high_press_moves.dart';
import 'live_game_moves.dart';
import 'mines_moves.dart';
import 'radar_moves.dart';
import 'reveal_moves.dart';
import 'siege_moves.dart';
import 'thread_moves.dart';
import 'vault_moves.dart';

/// Every game's moves for one live run: the only test_live file that knows every game, as
/// `game_registry.dart` is in the app.
class LiveMoves {
  LiveMoves(LiveMoveContext context)
    : firstMover = FirstMoverMoves(context),
      reveal = RevealMoves(context),
      grid = GridMoves(context),
      mines = MinesMoves(context),
      auction = AuctionMoves(context),
      vault = VaultMoves(context),
      hex = HexMoves(context),
      bridge = BridgeMoves(context),
      thread = ThreadMoves(context),
      highPress = HighPressMoves(context),
      radar = RadarMoves(context),
      siege = SiegeMoves(context);

  final FirstMoverMoves firstMover;
  final RevealMoves reveal;
  final GridMoves grid;
  final MinesMoves mines;
  final AuctionMoves auction;
  final VaultMoves vault;
  final HexMoves hex;
  final BridgeMoves bridge;
  final ThreadMoves thread;
  final HighPressMoves highPress;
  final RadarMoves radar;
  final SiegeMoves siege;

  late final _games = <LiveGameMoves>[
    reveal,
    grid,
    mines,
    auction,
    vault,
    hex,
    bridge,
    thread,
    highPress,
    radar,
    siege,
  ];

  /// Rock-paper-scissors before the first round, then the move of whichever game is playing.
  Future<void> play(BattleState battle) async {
    final moves = switch (battle.phase) {
      BattlePhase.pickingFirst => <LiveGameMoves>[firstMover],
      BattlePhase.inProgress => _games,
      BattlePhase.waitingReady ||
      BattlePhase.cancelled ||
      BattlePhase.completed ||
      BattlePhase.endedWhileAway => const <LiveGameMoves>[],
    };
    for (final move in moves) {
      await move.play(battle);
    }
  }

  void record(BattleServerEvent event) {
    firstMover.record(event);
    for (final move in _games) {
      move.record(event);
    }
  }
}
