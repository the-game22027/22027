import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/models/hub_preview_models.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/head_to_head_parts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Last time they met": the latest meeting (each score beside its team, then competition and
/// date), and the tally of the last meetings as three columns over a bar. Names wrap, never cut.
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
    final dateText = '\u2066${date.day}/${date.month}/${date.year}\u2069';
    return DetailsCard(
      title: l10n.matchDetailsHeadToHeadTitle,
      caption: l10n.matchDetailsHeadToHeadCaption(headToHead.meetings.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LastMeetingRow(meeting: last),
          const SizedBox(height: MatchSpacing.small),
          Text(
            [?last.competitionName, dateText].join(' · '),
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 12),
          ),
          const Divider(
            height: MatchSpacing.extraLarge,
            color: NightMatchColors.faintLine,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TallyColumn(
                  count: headToHead.homeWins,
                  label: match.homeTeam.name,
                  color: NightMatchColors.accent,
                ),
              ),
              Expanded(
                child: TallyColumn(
                  count: headToHead.draws,
                  label: l10n.matchDetailsHeadToHeadDraws,
                  color: NightMatchColors.muted,
                ),
              ),
              Expanded(
                child: TallyColumn(
                  count: headToHead.awayWins,
                  label: match.awayTeam.name,
                  color: NightMatchColors.rival,
                ),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.medium),
          ExcludeSemantics(
            child: SizedBox(
              height: 8,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TallySegment(
                    flex: headToHead.homeWins,
                    color: NightMatchColors.accent,
                  ),
                  TallySegment(
                    flex: headToHead.draws,
                    color: NightMatchColors.disabled,
                  ),
                  TallySegment(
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
}
