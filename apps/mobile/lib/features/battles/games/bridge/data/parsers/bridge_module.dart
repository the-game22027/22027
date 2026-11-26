import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/bridge/data/parsers/bridge_parser.dart';
import 'package:the_game/features/battles/games/bridge/data/parsers/bridge_snapshot_reader.dart';

/// `BRIDGE` for the engine (`08 §16`).
const bridgeModule = GameModule(
  gameType: GameType.bridge,
  eventNames: {'bridge:turn', 'bridge:question', 'bridge:drawn'},
  parseRoundStart: parseBridgeRoundStart,
  parseEvent: parseBridgeEvent,
  readSnapshotRound: readBridgeSnapshotRound,
);
