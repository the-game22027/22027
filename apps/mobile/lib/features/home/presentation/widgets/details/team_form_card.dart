import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/models/hub_preview_models.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Form": each team's standing and last five results, newest first, inside separated tiles so
/// team names, standings and chips never crowd each other.
class TeamFormCard extends StatelessWidget {
  const TeamFormCard({required this.match, required this.preview, super.key});

  final HubMatch match;
  final HubMatchPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DetailsCard(
      title: l10n.matchDetailsFormTitle,
      caption: l10n.matchDetailsFormCaption,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TeamFormTile(team: match.homeTeam, form: preview.homeForm),
          const SizedBox(height: MatchSpacing.small + 2),
          _TeamFormTile(team: match.awayTeam, form: preview.awayForm),
        ],
      ),
    );
  }
}

class _TeamFormTile extends StatelessWidget {
  const _TeamFormTile({required this.team, required this.form});

  final HubTeam team;
  final HubTeamForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final standing = form.standing;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.faintLine),
      ),
      child: Padding(
        padding: const EdgeInsets.all(MatchSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                NetworkCrest(
                  code: team.badgeCode,
                  imageUrl: team.crestUrl,
                  size: 28,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        team.name,
                        style: context.matchText.label.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (standing != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          l10n.matchDetailsStanding(
                            standing.position,
                            standing.points,
                          ),
                          style: context.matchText.caption.copyWith(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (form.results.isNotEmpty) ...[
              const SizedBox(height: MatchSpacing.small + 2),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final result in form.results)
                    _ResultChip(result: result),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultChip extends StatelessWidget {
  const _ResultChip({required this.result});

  final HubFormResult result;

  @override
  Widget build(BuildContext context) {
    final text = formatFormResult(result, AppLocalizations.of(context));
    final (background, foreground, border) = switch (result) {
      HubFormResult.win => (
        NightMatchColors.right.withValues(alpha: 0.16),
        NightMatchColors.right,
        NightMatchColors.right.withValues(alpha: 0.35),
      ),
      HubFormResult.draw => (
        NightMatchColors.raisedHigh,
        NightMatchColors.chalk,
        NightMatchColors.line,
      ),
      HubFormResult.loss => (
        NightMatchColors.wrong.withValues(alpha: 0.16),
        NightMatchColors.wrong,
        NightMatchColors.wrong.withValues(alpha: 0.35),
      ),
    };
    return Semantics(
      label: text.label,
      excludeSemantics: true,
      child: Container(
        width: 30,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border),
        ),
        child: Text(
          text.letter,
          style: context.matchText.label.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: foreground,
          ),
        ),
      ),
    );
  }
}
