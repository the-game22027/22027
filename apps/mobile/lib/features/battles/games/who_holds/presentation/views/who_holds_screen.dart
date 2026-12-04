import 'package:flutter/widgets.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/game_screen_coming_soon.dart';

/// Live screen of `WHO_HOLDS` (مين معاه؟, `08` §24); full views built in Step 7.
class WhoHoldsScreen extends StatelessWidget {
  const WhoHoldsScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) => GameScreenComingSoon(battle: battle);
}
