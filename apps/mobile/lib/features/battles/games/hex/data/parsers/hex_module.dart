import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/hex/data/parsers/hex_parser.dart';
import 'package:the_game/features/battles/games/hex/data/parsers/hex_snapshot_reader.dart';

/// `HEX` for the engine (`08 §13`).
const hexModule = GameModule(
  gameType: GameType.hex,
  eventNames: {
    'hex:turn',
    'hex:race',
    'hex:answered',
    'hex:claimed',
    'hex:expired',
  },
  parseRoundStart: parseHexRoundStart,
  parseEvent: parseHexEvent,
  readSnapshotRound: readHexSnapshotRound,
);
