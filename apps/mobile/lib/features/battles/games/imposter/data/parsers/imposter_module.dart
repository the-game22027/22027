import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/imposter/data/parsers/imposter_parser.dart';
import 'package:the_game/features/battles/games/imposter/data/parsers/imposter_snapshot_reader.dart';

/// `IMPOSTER` for the engine (`08 §18`).
const imposterModule = GameModule(
  gameType: GameType.imposter,
  eventNames: {
    'imposter:turn',
    'imposter:clue',
    'imposter:vote-open',
    'imposter:voted',
    'imposter:revealed',
  },
  parseRoundStart: parseImposterRoundStart,
  parseEvent: parseImposterEvent,
  readSnapshotRound: readImposterSnapshotRound,
);
