import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_ring.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_hold_scope.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Over the last round's result when the battle is over (games UX pass §10.2): «صفارة النهاية!»
/// and «النتيجة», whose ring runs down until the battle host opens the final whistle by itself.
class BattleFinalWhistleStrip extends StatelessWidget {
  const BattleFinalWhistleStrip({required this.onShowFinalScore, super.key});

  final VoidCallback onShowFinalScore;

  /// How long the last round's result shows before the final whistle opens by itself.
  static const showFor = Duration(seconds: 5);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.screenGutter,
        0,
        MatchSpacing.screenGutter,
        MediaQuery.paddingOf(context).bottom,
      ),
      child: SizedBox(
        height: BattleHoldStripMetrics.height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.pill),
            border: Border.all(color: NightMatchColors.yellowCard),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.medium,
            ),
            child: Row(
              children: [
                const AppIcon(
                  AppIcons.flag,
                  size: 22,
                  color: NightMatchColors.yellowCard,
                ),
                const SizedBox(width: MatchSpacing.small),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.battleFinalWhistleTitle,
                        maxLines: 1,
                        style: context.matchText.label,
                      ),
                      Text(
                        l10n.battleFinalWhistleBody,
                        maxLines: 1,
                        style: context.matchText.caption,
                      ),
                    ],
                  ),
                ),
                _ResultButton(
                  label: l10n.battleFinalWhistleButton,
                  onPressed: onShowFinalScore,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultButton extends StatelessWidget {
  const _ResultButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 1, end: 0),
    duration: BattleFinalWhistleStrip.showFor,
    builder: (context, fraction, child) => CustomPaint(
      foregroundPainter: BattleHoldRingPainter(
        fraction: fraction,
        color: NightMatchColors.yellowCard,
      ),
      child: child,
    ),
    child: Padding(
      padding: const EdgeInsets.all(MatchSpacing.tiny),
      child: Semantics(
        button: true,
        label: label,
        onTap: onPressed,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onPressed,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: MatchSizes.touchTarget,
            ),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.large,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: NightMatchColors.yellowCard,
              borderRadius: BorderRadius.circular(MatchRadius.pill),
            ),
            child: Text(
              label,
              style: context.matchText.button.copyWith(
                color: NightMatchColors.pitchNight,
                fontSize: 14,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
