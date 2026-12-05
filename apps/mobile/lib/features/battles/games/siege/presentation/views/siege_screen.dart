import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/game_screen_coming_soon.dart';

/// The live screen of `SIEGE` (الحصار). Replaced once `design/preview/project/Siege*.dc.html`
/// artboards are published and approved; `game_screens.dart` already points here.
class SiegeScreen extends StatelessWidget {
  const SiegeScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) => GameScreenComingSoon(battle: battle);
}
