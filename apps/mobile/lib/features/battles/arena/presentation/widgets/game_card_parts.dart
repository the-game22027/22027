import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

class GameCardSeatsPill extends StatelessWidget {
  const GameCardSeatsPill({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.pitchNight.withValues(alpha: 0.78),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Text(
        label,
        style: context.matchText.digits.copyWith(fontSize: 12),
      ),
    ),
  );
}

class GameCardHowToPlayButton extends StatelessWidget {
  const GameCardHowToPlayButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: PressableSurface(
      onTap: onPressed,
      isCircle: true,
      child: SizedBox.square(
        dimension: 44,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: NightMatchColors.pitchNight.withValues(alpha: 0.78),
              shape: BoxShape.circle,
              border: Border.all(color: NightMatchColors.line),
            ),
            child: const SizedBox.square(
              dimension: 30,
              child: Center(
                child: AppIcon(
                  AppIcons.infoMark,
                  size: 16,
                  color: NightMatchColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
