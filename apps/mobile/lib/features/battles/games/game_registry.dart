/// Every game the app can play, for the engine's parser (ADR-0028). The only file that knows
/// every game: adding a game is one folder and one line here.
library;

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/auction/data/parsers/auction_module.dart';
import 'package:the_game/features/battles/games/bridge/data/parsers/bridge_module.dart';
import 'package:the_game/features/battles/games/exclusive/data/parsers/exclusive_module.dart';
import 'package:the_game/features/battles/games/forged/data/parsers/forged_module.dart';
import 'package:the_game/features/battles/games/grid/data/parsers/grid_module.dart';
import 'package:the_game/features/battles/games/hex/data/parsers/hex_module.dart';
import 'package:the_game/features/battles/games/high_press/data/parsers/high_press_module.dart';
import 'package:the_game/features/battles/games/imposter/data/parsers/imposter_module.dart';
import 'package:the_game/features/battles/games/lineup/data/parsers/lineup_module.dart';
import 'package:the_game/features/battles/games/mines/data/parsers/mines_module.dart';
import 'package:the_game/features/battles/games/one_two/data/parsers/one_two_module.dart';
import 'package:the_game/features/battles/games/radar/data/parsers/radar_module.dart';
import 'package:the_game/features/battles/games/reveal/data/parsers/reveal_module.dart';
import 'package:the_game/features/battles/games/siege/data/parsers/siege_module.dart';
import 'package:the_game/features/battles/games/thread/data/parsers/thread_module.dart';
import 'package:the_game/features/battles/games/vault/data/parsers/vault_module.dart';
import 'package:the_game/features/battles/games/who_holds/data/parsers/who_holds_module.dart';

const gameModules = <GameModule>[
  buzzerModule,
  whoIsPlayerModule,
  careerModule,
  gridModule,
  minesModule,
  auctionModule,
  hexModule,
  vaultModule,
  lineupModule,
  onetwoModule,
  bridgeModule,
  threadModule,
  imposterModule,
  highPressModule,
  radarModule,
  exclusiveModule,
  whoHoldsModule,
  forgedModule,
  siegeModule,
];

GameModule? findGameModuleForType(GameType gameType) =>
    gameModules.where((module) => module.gameType == gameType).firstOrNull;

GameModule? findGameModuleForEvent(String eventName) => gameModules
    .where((module) => module.eventNames.contains(eventName))
    .firstOrNull;
