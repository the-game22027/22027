import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/who_holds/data/parsers/who_holds_parser.dart';
import 'package:the_game/features/battles/games/who_holds/data/parsers/who_holds_snapshot_reader.dart';

/// `WHO_HOLDS` (مين معاه؟, `08` §24) for the battle engine.
const whoHoldsModule = GameModule(
  gameType: GameType.whoHolds,
  eventNames: {
    'whoHolds:conditions',
    'whoHolds:seat',
    'whoHolds:card',
    'whoHolds:started',
    'whoHolds:flip',
    'whoHolds:named',
    'whoHolds:missed',
    'whoHolds:survived',
    'whoHolds:star',
    'whoHolds:left',
  },
  parseRoundStart: parseWhoHoldsRoundStart,
  parseEvent: parseWhoHoldsEvent,
  readSnapshotRound: readWhoHoldsSnapshotRound,
);
