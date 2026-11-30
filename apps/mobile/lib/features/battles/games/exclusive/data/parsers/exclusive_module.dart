import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/exclusive/data/parsers/exclusive_parser.dart';
import 'package:the_game/features/battles/games/exclusive/data/parsers/exclusive_snapshot_reader.dart';

/// `EXCLUSIVE` for the engine (`08` §23).
const exclusiveModule = GameModule(
  gameType: GameType.exclusive,
  eventNames: {'exclusive:picked', 'exclusive:progress'},
  parseRoundStart: parseExclusiveRoundStart,
  parseEvent: parseExclusiveEvent,
  readSnapshotRound: readExclusiveSnapshotRound,
);
