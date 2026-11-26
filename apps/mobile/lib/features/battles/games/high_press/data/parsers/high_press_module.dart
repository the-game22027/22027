import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/high_press/data/parsers/high_press_parser.dart';
import 'package:the_game/features/battles/games/high_press/data/parsers/high_press_snapshot_reader.dart';

/// `HIGH_PRESS` for the engine (`08 §20`).
const highPressModule = GameModule(
  gameType: GameType.highPress,
  eventNames: {'press:turn', 'press:stacked', 'press:prove-started'},
  parseRoundStart: parseHighPressRoundStart,
  parseEvent: parseHighPressEvent,
  readSnapshotRound: readHighPressSnapshotRound,
);
