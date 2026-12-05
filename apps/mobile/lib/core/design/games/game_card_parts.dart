import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// How many play a game (artboard `GameCard`, footer).
class GameCardSeatsPill extends StatelessWidget {
  const GameCardSeatsPill({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(
            AppIcons.people,
            size: 13,
            color: NightMatchColors.muted,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            textDirection: TextDirection.ltr,
            style: context.matchText.digits.copyWith(fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

/// The (i) in a card's footer: how the game plays.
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
      child: const SizedBox.square(
        dimension: 44,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: NightMatchColors.raised,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(
              dimension: 30,
              child: Center(
                child: AppIcon(
                  AppIcons.infoMark,
                  size: 16,
                  color: NightMatchColors.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
