import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/lineup/data/parsers/lineup_parser.dart';
import 'package:the_game/features/battles/games/lineup/data/parsers/lineup_snapshot_reader.dart';

/// `LINEUP` for the engine (`08 §14`).
const lineupModule = GameModule(
  gameType: GameType.lineup,
  eventNames: {
    'lineup:placed',
    'lineup:wrong',
    'lineup:accused',
    'lineup:hint',
  },
  parseRoundStart: parseLineupRoundStart,
  parseEvent: parseLineupEvent,
  readSnapshotRound: readLineupSnapshotRound,
);
