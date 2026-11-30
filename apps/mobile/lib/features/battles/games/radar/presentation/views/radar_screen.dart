import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/game_screen_coming_soon.dart';

/// Live screen of `RADAR` (الرادار, `08` §22). A placeholder until the Carbon session builds it
/// from the `RadarDeal`, `RadarHunt` and `RadarResult` artboards (screens-plan §3.4).
class RadarScreen extends StatelessWidget {
  const RadarScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) => GameScreenComingSoon(battle: battle);
}
