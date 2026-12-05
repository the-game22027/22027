import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/game_screen_coming_soon.dart';

/// The live screen of مضروبة. The next step replaces this placeholder with the `Forged*`
/// artboards; `game_screens.dart` already points here.
class ForgedScreen extends StatelessWidget {
  const ForgedScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) => GameScreenComingSoon(battle: battle);
}
