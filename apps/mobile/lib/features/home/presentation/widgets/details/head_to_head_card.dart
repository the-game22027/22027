import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/models/hub_preview_models.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Last time they met": the latest meeting and the wins and draws of the last meetings, as a bar.
class HeadToHeadCard extends StatelessWidget {
  const HeadToHeadCard({
    required this.match,
    required this.headToHead,
    super.key,
  });

  final HubMatch match;
  final HubHeadToHead headToHead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = headToHead.meetings.first;
    final date = last.kickoffAt.toLocal();
    return DetailsCard(
      title: l10n.matchDetailsHeadToHeadTitle,
      caption: '\u2066${date.day}/${date.month}/${date.year}\u2069',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: NightMatchColors.raised,
              borderRadius: BorderRadius.circular(MatchRadius.large),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MatchSpacing.medium,
                vertical: 10,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      last.homeTeamName,
                      style: context.matchText.label,
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${last.homeScore} - ${last.awayScore}',
                      style: context.matchText.digits.copyWith(
                        fontSize: 26,
                        height: 1,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      last.awayTeamName,
                      textAlign: TextAlign.end,
                      style: context.matchText.label,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (last.competitionName case final competition?) ...[
            const SizedBox(height: MatchSpacing.small),
            Text(
              competition,
              textAlign: TextAlign.center,
              style: context.matchText.caption.copyWith(fontSize: 12),
            ),
          ],
          const Divider(
            height: MatchSpacing.extraLarge,
            color: NightMatchColors.faintLine,
          ),
          Row(
            children: [
              Text(
                '${match.homeTeam.name} ${headToHead.homeWins}',
                style: _sideStyle(context, NightMatchColors.accent),
              ),
              Expanded(
                child: Text(
                  l10n.matchDetailsHeadToHeadSummary(
                    headToHead.draws,
                    headToHead.meetings.length,
                  ),
                  textAlign: TextAlign.center,
                  style: context.matchText.caption.copyWith(fontSize: 12),
                ),
              ),
              Text(
                '${match.awayTeam.name} ${headToHead.awayWins}',
                style: _sideStyle(context, NightMatchColors.rival),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.small),
          ExcludeSemantics(
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  _Segment(
                    flex: headToHead.homeWins,
                    color: NightMatchColors.accent,
                  ),
                  _Segment(
                    flex: headToHead.draws,
                    color: NightMatchColors.disabled,
                  ),
                  _Segment(
                    flex: headToHead.awayWins,
                    color: NightMatchColors.rival,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _sideStyle(BuildContext context, Color color) =>
      context.matchText.caption.copyWith(fontSize: 12, color: color);
}

class _Segment extends StatelessWidget {
  const _Segment({required this.flex, required this.color});

  final int flex;
  final Color color;

  @override
  Widget build(BuildContext context) => flex == 0
      ? const SizedBox.shrink()
      : Expanded(
          flex: flex,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        );
}
