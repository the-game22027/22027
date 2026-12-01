import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/radar/data/parsers/radar_parser.dart';
import 'package:the_game/features/battles/games/radar/data/parsers/radar_snapshot_reader.dart';

/// `RADAR` for the engine (`08` §22).
const radarModule = GameModule(
  gameType: GameType.radar,
  eventNames: {'radar:hidden', 'radar:hunt', 'radar:read'},
  parseRoundStart: parseRadarRoundStart,
  parseEvent: parseRadarEvent,
  readSnapshotRound: readRadarSnapshotRound,
);
