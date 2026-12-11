import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/games/art/game_art.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/match_found_program.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One game in the programme: its scene, its name and tagline, and how many rounds.
class MatchFoundProgramRow extends StatelessWidget {
  const MatchFoundProgramRow({
    required this.line,
    required this.isFirstUp,
    super.key,
  });

  final MatchProgramLine line;
  final bool isFirstUp;

  static const thumbnailSize = 48.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final guide = describeGameGuide(line.gameType, l10n);
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(MatchRadius.small),
          child: SizedBox(
            width: thumbnailSize,
            height: thumbnailSize,
            child: GameArt(gameType: line.gameType, hasGround: true),
          ),
        ),
        const SizedBox(width: MatchSpacing.medium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                guide.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.label.copyWith(fontSize: 16),
              ),
              Text(
                guide.tagline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.caption,
              ),
              if (isFirstUp) ...[
                const SizedBox(height: MatchSpacing.tiny),
                Pill(
                  label: l10n.battleMatchFoundFirstUp,
                  compact: true,
                  color: NightMatchColors.accent,
                  background: NightMatchColors.accent.withValues(alpha: 0.16),
                ),
              ],
            ],
          ),
        ),
        if (line.roundCount != null) ...[
          const SizedBox(width: MatchSpacing.small),
          Pill(label: l10n.battleRoundsCount(line.roundCount!), compact: true),
        ],
      ],
    );
  }
}
