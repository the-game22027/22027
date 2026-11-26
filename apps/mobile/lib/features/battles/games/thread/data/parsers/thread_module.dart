import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/thread/data/parsers/thread_parser.dart';
import 'package:the_game/features/battles/games/thread/data/parsers/thread_snapshot_reader.dart';

/// `THREAD` for the engine (`08 §17`).
const threadModule = GameModule(
  gameType: GameType.thread,
  eventNames: {
    'thread:progress',
    'thread:locked',
    'thread:jumped',
    'thread:hint',
  },
  parseRoundStart: parseThreadRoundStart,
  parseEvent: parseThreadEvent,
  readSnapshotRound: readThreadSnapshotRound,
);
