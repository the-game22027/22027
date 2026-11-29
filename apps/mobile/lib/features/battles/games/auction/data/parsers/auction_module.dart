import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/auction/data/parsers/auction_parser.dart';
import 'package:the_game/features/battles/games/auction/data/parsers/auction_snapshot_reader.dart';

/// `AUCTION` for the engine (`08 §11`).
const auctionModule = GameModule(
  gameType: GameType.auction,
  eventNames: {
    'auction:picked',
    'auction:turn',
    'auction:bid',
    'auction:proof',
    'auction:answered',
    'auction:steal',
  },
  parseRoundStart: parseAuctionRoundStart,
  parseEvent: parseAuctionEvent,
  readSnapshotRound: readAuctionSnapshotRound,
);
