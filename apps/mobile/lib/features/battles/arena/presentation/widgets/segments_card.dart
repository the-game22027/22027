import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The games of this match in order, each with its line and rounds (artboard `MatchFound`).
class SegmentsCard extends StatelessWidget {
  const SegmentsCard({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SolidCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.battleSegmentsCount(battle.segments.length),
            style: context.matchText.caption.copyWith(fontSize: 13),
          ),
          for (final segment in battle.segments) ...[
            const SizedBox(height: MatchSpacing.medium),
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: NightMatchColors.raisedHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${segment.segmentNo}',
                    style: context.matchText.digits.copyWith(
                      fontSize: 16,
                      color: NightMatchColors.accent,
                    ),
                  ),
                ),
                const SizedBox(width: MatchSpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        describeGameGuide(segment.gameType, l10n).name,
                        style: context.matchText.label.copyWith(fontSize: 16),
                      ),
                      Text(
                        describeGameGuide(segment.gameType, l10n).tagline,
                        style: context.matchText.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Text(
                  l10n.battleRoundsCount(segment.roundCount),
                  style: context.matchText.caption,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
