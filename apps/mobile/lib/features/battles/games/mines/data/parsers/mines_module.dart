import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/mines/data/parsers/mines_parser.dart';
import 'package:the_game/features/battles/games/mines/data/parsers/mines_snapshot_reader.dart';

/// `MINES` for the engine (`08 §10`).
const minesModule = GameModule(
  gameType: GameType.mines,
  eventNames: {'mines:turn', 'mines:answered', 'mines:scanned'},
  parseRoundStart: parseMinesRoundStart,
  parseEvent: parseMinesEvent,
  readSnapshotRound: readMinesSnapshotRound,
);
