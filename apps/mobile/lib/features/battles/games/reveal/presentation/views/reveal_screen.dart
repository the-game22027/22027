import 'package:flutter/widgets.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/game_screen_coming_soon.dart';
import 'package:the_game/features/battles/games/reveal/presentation/views/buzzer_screen.dart';

/// The live screen of the reveal games: البازر is built; مين اللاعب؟ keeps the placeholder until
/// its artboards are built. `game_screens.dart` already points here.
class RevealScreen extends StatelessWidget {
  const RevealScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) => battle.gameType == GameType.buzzer
      ? BuzzerScreen(battle: battle)
      : GameScreenComingSoon(battle: battle);
}
