import 'package:flutter/material.dart';

import 'package:the_game/features/battles/arena/presentation/widgets/battle_final_whistle_strip.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_hold_scope.dart';

/// Draws a strip over the game screen [child] and reserves its height: «نكمل» between rounds,
/// or «صفارة النهاية» over the last round's result when [onShowFinalScore] is given (games UX
/// pass §10.2).
///
/// The tree has the same shape with or without a strip, so the game screen keeps its state when
/// one opens. The strip sits in its own [Material] so its text uses the app theme: a bare
/// [Stack] sibling of a [Scaffold] would otherwise inherit Flutter's fallback text style (a
/// yellow double underline).
class BattleHoldOverlay extends StatelessWidget {
  const BattleHoldOverlay({
    required this.battle,
    required this.child,
    this.onShowFinalScore,
    super.key,
  });

  final BattleState battle;
  final Widget child;

  /// Opens the final whistle screen; given only once the battle is over.
  final VoidCallback? onShowFinalScore;

  @override
  Widget build(BuildContext context) {
    final hold = battle.hold;
    final onShowFinalScore = this.onShowFinalScore;
    final strip = onShowFinalScore != null
        ? BattleFinalWhistleStrip(onShowFinalScore: onShowFinalScore)
        : hold == null
        ? null
        : BattleHoldStrip(battle: battle, hold: hold);
    return BattleHoldScope(
      reservedBottomHeight: strip == null
          ? 0
          : BattleHoldStripMetrics.reservedBottomHeight(
              MediaQuery.paddingOf(context).bottom,
            ),
      child: Stack(
        children: [
          child,
          if (strip != null)
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: Material(type: MaterialType.transparency, child: strip),
            ),
        ],
      ),
    );
  }
}
