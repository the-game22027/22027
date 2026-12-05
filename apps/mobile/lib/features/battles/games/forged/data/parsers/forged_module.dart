import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/forged/data/parsers/forged_parser.dart';
import 'package:the_game/features/battles/games/forged/data/parsers/forged_snapshot_reader.dart';

/// `FORGED` for the engine (`08` §26).
const forgedModule = GameModule(
  gameType: GameType.forged,
  eventNames: {'forged:forge', 'forged:progress', 'forged:investigate'},
  parseRoundStart: parseForgedRoundStart,
  parseEvent: parseForgedEvent,
  readSnapshotRound: readForgedSnapshotRound,
);
