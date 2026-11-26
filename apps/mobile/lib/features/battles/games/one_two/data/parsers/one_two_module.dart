import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/one_two/data/parsers/one_two_parser.dart';
import 'package:the_game/features/battles/games/one_two/data/parsers/one_two_snapshot_reader.dart';

/// `ONE_TWO` for the engine (`08 §15`).
const onetwoModule = GameModule(
  gameType: GameType.oneTwo,
  eventNames: {
    'oneTwo:offer',
    'oneTwo:passed',
    'oneTwo:returned',
    'oneTwo:missed',
  },
  parseRoundStart: parseOneTwoRoundStart,
  parseEvent: parseOneTwoEvent,
  readSnapshotRound: readOneTwoSnapshotRound,
);
