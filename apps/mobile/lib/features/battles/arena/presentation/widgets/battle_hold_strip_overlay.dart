import 'package:flutter/material.dart';

import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_hold_scope.dart';

/// Draws the «نكمل» strip over [child] and reserves its height for the game screen.
///
/// The strip sits in its own [Material] so its text uses the app theme. A bare
/// [Stack] sibling of a [Scaffold] would otherwise inherit Flutter's fallback
/// text style (a yellow double underline).
class BattleHoldOverlay extends StatelessWidget {
  const BattleHoldOverlay({
    required this.battle,
    required this.child,
    super.key,
  });

  final BattleState battle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final hold = battle.hold;
    if (hold == null) return child;
    final reserved = BattleHoldStripMetrics.reservedBottomHeight(
      MediaQuery.paddingOf(context).bottom,
    );
    return BattleHoldScope(
      reservedBottomHeight: reserved,
      child: Stack(
        children: [
          child,
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            child: Material(
              type: MaterialType.transparency,
              child: BattleHoldStrip(battle: battle, hold: hold),
            ),
          ),
        ],
      ),
    );
  }
}
