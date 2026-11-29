import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/grid/data/parsers/grid_parser.dart';
import 'package:the_game/features/battles/games/grid/data/parsers/grid_snapshot_reader.dart';

/// `GRID` for the engine (`08 §3.2`).
const gridModule = GameModule(
  gameType: GameType.grid,
  eventNames: {'grid:turn', 'grid:claimed', 'grid:missed'},
  parseRoundStart: parseGridRoundStart,
  parseEvent: parseGridEvent,
  readSnapshotRound: readGridSnapshotRound,
);
