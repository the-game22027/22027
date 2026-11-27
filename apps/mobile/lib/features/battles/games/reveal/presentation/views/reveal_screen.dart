import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/game_screen_coming_soon.dart';

/// The live screen of this game (البازر, مين اللاعب؟). Phase 2 of the screens plan replaces this placeholder
/// with the game's artboards; `game_screens.dart` already points here.
class RevealScreen extends StatelessWidget {
  const RevealScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) => GameScreenComingSoon(battle: battle);
}
