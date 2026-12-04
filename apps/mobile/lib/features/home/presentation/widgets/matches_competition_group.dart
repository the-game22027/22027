import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_card_group.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_state.dart';
import 'package:the_game/features/home/presentation/widgets/hub_match_card_tile.dart';
import 'package:the_game/features/home/presentation/widgets/matches_competition_row.dart';

/// One competition's matches on the selected day: a compact league header (crest, name, optional
/// round, live indicator and match count) followed by one shared card holding all matches of that
/// league separated by dotted dividers.
class MatchesCompetitionGroupSection extends StatelessWidget {
  const MatchesCompetitionGroupSection({
    required this.group,
    required this.ownPredictions,
    required this.nowUtc,
    required this.onAdjustPrediction,
    required this.onOpenMatch,
    super.key,
  });

  final MatchesCompetitionGroup group;
  final Map<String, HubOwnPrediction> ownPredictions;
  final DateTime nowUtc;
  final void Function(
    HubMatch match, {
    required bool isHome,
    required int delta,
  })
  onAdjustPrediction;
  final ValueChanged<HubMatch> onOpenMatch;

  @override
  Widget build(BuildContext context) {
    final text = context.matchText;
    final round = group.roundLabel;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 2,
              end: 2,
              bottom: MatchSpacing.small,
            ),
            child: Row(
              children: [
                CompetitionCrest(
                  code: group.competitionCode,
                  emblemUrl: group.competitionEmblemUrl,
                  size: 24,
                ),
                const SizedBox(width: MatchSpacing.small),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: group.competitionName,
                          style: text.label.copyWith(fontSize: 14),
                        ),
                        if (round != null)
                          TextSpan(
                            text: ' · $round',
                            style: text.caption.copyWith(fontSize: 12),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: MatchSpacing.small),
                if (group.hasLiveMatch) ...[
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      color: NightMatchColors.wrong,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(dimension: 6),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  '${group.matches.length}',
                  textDirection: TextDirection.ltr,
                  style: text.digits.copyWith(
                    fontSize: 13,
                    color: NightMatchColors.muted,
                  ),
                ),
              ],
            ),
          ),
          MatchCardGroup(
            children: [
              for (final match in group.matches)
                HubMatchCardTile(
                  match: match,
                  ownPrediction: ownPredictions[match.id],
                  nowUtc: nowUtc,
                  isEmbedded: true,
                  onAdjustPrediction: ({required isHome, required delta}) =>
                      onAdjustPrediction(match, isHome: isHome, delta: delta),
                  onTap: () => onOpenMatch(match),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
