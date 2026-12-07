import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_name_chip.dart';

/// One starter on the pitch: a circle with his shirt number and his name under it, whole. Tap it
/// to forge or to accuse the name. At the reveal the forged name is struck through in red with
/// the truth under it in green, and the one you accused has a ring.
class ForgedPitchPlayer extends StatelessWidget {
  const ForgedPitchPlayer({
    required this.name,
    required this.number,
    required this.semanticLabel,
    required this.circleSize,
    super.key,
    this.look = ForgedChipLook.plain,
    this.truth,
    this.hasRing = false,
    this.isCaptain = false,
    this.onTap,
  });

  final String name;
  final int? number;
  final String semanticLabel;
  final double circleSize;
  final ForgedChipLook look;
  final String? truth;
  final bool hasRing;
  final bool isCaptain;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (fill, edge, color) = switch (look) {
      ForgedChipLook.plain => (
        NightMatchColors.raised,
        NightMatchColors.chalk.withValues(alpha: .35),
        NightMatchColors.ink,
      ),
      ForgedChipLook.selected => (
        NightMatchColors.accent.withValues(alpha: .22),
        NightMatchColors.accent,
        NightMatchColors.accent,
      ),
      ForgedChipLook.forged => (
        NightMatchColors.wrong.withValues(alpha: .18),
        NightMatchColors.wrong,
        NightMatchColors.wrong,
      ),
    };
    final label = context.matchText.label.copyWith(
      fontSize: 11,
      height: 1.15,
      fontWeight: FontWeight.w500,
      color: color,
    );
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: PressableSurface(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 76,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: circleSize,
                        height: circleSize,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: fill,
                          border: Border.all(color: edge, width: 1.5),
                          boxShadow: hasRing
                              ? const [
                                  BoxShadow(
                                    color: NightMatchColors.accent,
                                    spreadRadius: 3,
                                  ),
                                  BoxShadow(
                                    color: NightMatchColors.pitchNight,
                                    spreadRadius: 1.5,
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          number == null ? '-' : '$number',
                          style: context.matchText.digits.copyWith(
                            fontSize: circleSize * .5,
                            height: 1,
                            color: color,
                          ),
                        ),
                      ),
                      if (isCaptain)
                        PositionedDirectional(
                          end: -4,
                          top: -3,
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              color: NightMatchColors.accent,
                              shape: BoxShape.circle,
                            ),
                            child: SizedBox.square(
                              dimension: 14,
                              child: Center(
                                child: Text(
                                  'C',
                                  style: context.matchText.label.copyWith(
                                    fontSize: 9,
                                    height: 1,
                                    fontWeight: FontWeight.w700,
                                    color: NightMatchColors.onAccent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: look == ForgedChipLook.forged
                        ? label.copyWith(
                            decoration: TextDecoration.lineThrough,
                            decorationColor: color,
                            decorationThickness: 2,
                          )
                        : label,
                  ),
                  if (truth != null)
                    Text(
                      truth!,
                      textAlign: TextAlign.center,
                      style: label.copyWith(
                        color: NightMatchColors.right,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
