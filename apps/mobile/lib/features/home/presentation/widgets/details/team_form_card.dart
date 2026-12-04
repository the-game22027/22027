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

/// "Form": each team's last five results, newest first, and its table position if there is one.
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
        children: [
          _TeamFormRow(team: match.homeTeam, form: preview.homeForm),
          const SizedBox(height: MatchSpacing.medium),
          _TeamFormRow(team: match.awayTeam, form: preview.awayForm),
        ],
      ),
    );
  }
}

class _TeamFormRow extends StatelessWidget {
  const _TeamFormRow({required this.team, required this.form});

  final HubTeam team;
  final HubTeamForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final standing = form.standing;
    return Row(
      children: [
        NetworkCrest(code: team.badgeCode, imageUrl: team.crestUrl, size: 28),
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
              if (standing != null)
                Text(
                  l10n.matchDetailsStanding(standing.position, standing.points),
                  style: context.matchText.caption.copyWith(fontSize: 12),
                ),
            ],
          ),
        ),
        for (final result in form.results) ...[
          const SizedBox(width: MatchSpacing.tiny),
          _ResultChip(result: result),
        ],
      ],
    );
  }
}

class _ResultChip extends StatelessWidget {
  const _ResultChip({required this.result});

  final HubFormResult result;

  @override
  Widget build(BuildContext context) {
    final text = formatFormResult(result, AppLocalizations.of(context));
    final (background, foreground) = switch (result) {
      HubFormResult.win => (
        NightMatchColors.right.withValues(alpha: 0.18),
        NightMatchColors.right,
      ),
      HubFormResult.draw => (
        NightMatchColors.raisedHigh,
        NightMatchColors.chalk,
      ),
      HubFormResult.loss => (
        NightMatchColors.wrong.withValues(alpha: 0.18),
        NightMatchColors.wrong,
      ),
    };
    return Semantics(
      label: text.label,
      excludeSemantics: true,
      child: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text.letter,
          style: context.matchText.label.copyWith(
            fontSize: 12,
            color: foreground,
          ),
        ),
      ),
    );
  }
}
