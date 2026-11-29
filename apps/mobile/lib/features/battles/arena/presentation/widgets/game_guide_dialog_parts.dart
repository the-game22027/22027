import 'package:flutter/material.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';

class GameGuideBadge extends StatelessWidget {
  const GameGuideBadge({
    required this.gameType,
    required this.accent,
    super.key,
  });

  final GameType gameType;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: accent.withValues(alpha: 0.14),
      shape: BoxShape.circle,
      border: Border.all(color: accent.withValues(alpha: 0.5)),
    ),
    child: Icon(findGameIcon(gameType), color: accent, size: 22),
  );
}

class GameGuideStepPage extends StatelessWidget {
  const GameGuideStepPage({
    super.key,
    required this.number,
    required this.text,
    required this.accent,
  });

  final int number;
  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        '$number',
        style: context.matchText.digits.copyWith(fontSize: 44, color: accent),
      ),
      const SizedBox(height: MatchSpacing.small),
      Text(
        text,
        textAlign: TextAlign.center,
        style: context.matchText.body.copyWith(fontSize: 16, height: 1.6),
      ),
    ],
  );
}

class GameGuideDots extends StatelessWidget {
  const GameGuideDots({
    super.key,
    required this.count,
    required this.active,
    required this.accent,
  });

  final int count;
  final int active;
  final Color accent;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var index = 0; index < count; index++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: index == active ? 22 : 7,
          height: 7,
          decoration: BoxDecoration(
            color: index == active ? accent : NightMatchColors.track,
            borderRadius: BorderRadius.circular(MatchRadius.pill),
          ),
        ),
    ],
  );
}
