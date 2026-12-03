import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

class GameCardWorldFade extends StatelessWidget {
  const GameCardWorldFade({required this.height, super.key});

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            NightMatchColors.card.withValues(alpha: 0),
            NightMatchColors.card,
          ],
          stops: const [0.4, 1],
        ),
      ),
    ),
  );
}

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

class GameCardAccentDot extends StatelessWidget {
  const GameCardAccentDot({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: color, blurRadius: 8)],
    ),
    child: const SizedBox.square(dimension: 8),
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
