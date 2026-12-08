import 'package:flutter/material.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';

/// How the game plays, on the page (artboard `GameSetupNext`): its guide's steps, numbered, in one
/// card. It replaces the "how to play" button the setup had.
class GameSetupSteps extends StatelessWidget {
  const GameSetupSteps({
    required this.gameType,
    required this.steps,
    super.key,
  });

  final GameType gameType;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final accent = findGameAccentColor(gameType);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NightMatchColors.faintLine),
      ),
      child: Column(
        children: [
          for (final (index, step) in steps.indexed) ...[
            if (index > 0)
              const Divider(height: 1, color: NightMatchColors.faintLine),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 30,
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: context.matchText.digits.copyWith(
                            fontSize: 15,
                            color: accent,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      step,
                      style: context.matchText.body.copyWith(
                        fontSize: 13.5,
                        height: 1.65,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
