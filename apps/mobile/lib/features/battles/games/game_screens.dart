/// The live screen of each game, for the battle host (ADR-0030, screens-plan §3.4). Every game
/// already has its line: phase 2 replaces a game's own screen file, never this list.
library;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/game_screen_coming_soon.dart';
import 'package:the_game/features/battles/games/auction/presentation/views/auction_screen.dart';
import 'package:the_game/features/battles/games/bridge/presentation/views/bridge_screen.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/views/exclusive_screen.dart';
import 'package:the_game/features/battles/games/forged/presentation/views/forged_screen.dart';
import 'package:the_game/features/battles/games/grid/presentation/views/grid_screen.dart';
import 'package:the_game/features/battles/games/hex/presentation/views/hex_screen.dart';
import 'package:the_game/features/battles/games/high_press/presentation/views/high_press_screen.dart';
import 'package:the_game/features/battles/games/imposter/presentation/views/imposter_screen.dart';
import 'package:the_game/features/battles/games/lineup/presentation/views/lineup_screen.dart';
import 'package:the_game/features/battles/games/mines/presentation/views/mines_screen.dart';
import 'package:the_game/features/battles/games/one_two/presentation/views/one_two_screen.dart';
import 'package:the_game/features/battles/games/radar/presentation/views/radar_screen.dart';
import 'package:the_game/features/battles/games/reveal/presentation/views/reveal_screen.dart';
import 'package:the_game/features/battles/games/siege/presentation/views/siege_screen.dart';
import 'package:the_game/features/battles/games/thread/presentation/views/thread_screen.dart';
import 'package:the_game/features/battles/games/vault/presentation/views/vault_screen.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/views/who_holds_screen.dart';

Widget buildGameScreen(BattleState battle) => switch (battle.gameType) {
  GameType.buzzer ||
  GameType.whoIsPlayer ||
  GameType.career => RevealScreen(battle: battle),
  GameType.grid => GridScreen(battle: battle),
  GameType.mines => MinesScreen(battle: battle),
  GameType.auction => AuctionScreen(battle: battle),
  GameType.vault => VaultScreen(battle: battle),
  GameType.hex => HexScreen(battle: battle),
  GameType.lineup => LineupScreen(battle: battle),
  GameType.oneTwo => OneTwoScreen(battle: battle),
  GameType.bridge => BridgeScreen(battle: battle),
  GameType.thread => ThreadScreen(battle: battle),
  GameType.imposter => ImposterScreen(battle: battle),
  GameType.highPress => HighPressScreen(battle: battle),
  GameType.radar => RadarScreen(battle: battle),
  GameType.exclusive => ExclusiveScreen(battle: battle),
  GameType.whoHolds => WhoHoldsScreen(battle: battle),
  GameType.forged => ForgedScreen(battle: battle),
  GameType.siege => SiegeScreen(battle: battle),
  GameType.unknown => GameScreenComingSoon(battle: battle),
};
