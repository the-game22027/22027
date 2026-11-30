import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/game_screen_coming_soon.dart';

/// Live screen of `EXCLUSIVE` (انفرادة, `08` §23). A placeholder until the Neon session builds it
/// from the `ExclusivePick`, `ExclusiveWrite`, `ExclusiveReveal` and `ExclusiveEnd` artboards
/// (screens-plan §3.4).
class ExclusiveScreen extends StatelessWidget {
  const ExclusiveScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) => GameScreenComingSoon(battle: battle);
}
