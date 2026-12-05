import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/siege/data/parsers/siege_parser.dart';
import 'package:the_game/features/battles/games/siege/data/parsers/siege_snapshot_reader.dart';

/// `SIEGE` (الحصار) for the engine (`08` §25).
const siegeModule = GameModule(
  gameType: GameType.siege,
  eventNames: {'siege:turn', 'siege:moved', 'siege:missed'},
  parseRoundStart: parseSiegeRoundStart,
  parseEvent: parseSiegeEvent,
  readSnapshotRound: readSiegeSnapshotRound,
);
