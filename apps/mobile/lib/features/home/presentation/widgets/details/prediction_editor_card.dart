import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/match_prediction_draft.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Your prediction" before kickoff: one row per team with its crest, name and goal stepper, then
/// the save button.
class PredictionEditorCard extends StatelessWidget {
  const PredictionEditorCard({
    required this.match,
    required this.draft,
    required this.onChangeGoals,
    required this.onSave,
    super.key,
  });

  final HubMatch match;
  final MatchPredictionDraft draft;
  final void Function({required bool isHome, required int delta}) onChangeGoals;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DetailsCard(
      title: l10n.matchDetailsYourPredictionTitle,
      caption: l10n.matchDetailsLocksAtKickoff,
      isHighlighted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TeamGoalsRow(
            team: match.homeTeam,
            goals: draft.homeGoals,
            onChange: (delta) => onChangeGoals(isHome: true, delta: delta),
          ),
          const SizedBox(height: MatchSpacing.small),
          _TeamGoalsRow(
            team: match.awayTeam,
            goals: draft.awayGoals,
            onChange: (delta) => onChangeGoals(isHome: false, delta: delta),
          ),
          const SizedBox(height: MatchSpacing.large),
          if (draft.isSaved)
            SecondaryButton(
              label: l10n.matchDetailsSavedPrediction,
              onPressed: null,
            )
          else
            AccentButton(
              label: l10n.matchDetailsSavePrediction,
              onPressed: onSave,
              isBusy: draft.isSaving,
            ),
        ],
      ),
    );
  }
}

/// One team: crest and name on the start side, its goals with − and + on the end side, so it is
/// clear which number belongs to which team.
class _TeamGoalsRow extends StatelessWidget {
  const _TeamGoalsRow({
    required this.team,
    required this.goals,
    required this.onChange,
  });

  final HubTeam team;
  final int goals;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.large),
    ),
    child: Padding(
      padding: const EdgeInsets.all(MatchSpacing.small),
      child: Row(
        children: [
          NetworkCrest(code: team.badgeCode, imageUrl: team.crestUrl, size: 36),
          const SizedBox(width: MatchSpacing.small),
          Expanded(
            child: Text(
              team.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.label.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: _GoalStepper(
              goals: goals,
              teamName: team.name,
              onChange: onChange,
            ),
          ),
        ],
      ),
    ),
  );
}

class _GoalStepper extends StatelessWidget {
  const _GoalStepper({
    required this.goals,
    required this.teamName,
    required this.onChange,
  });

  final int goals;
  final String teamName;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          symbol: '−',
          tooltip: l10n.matchesCardDecrementGoals(teamName),
          onPressed: () => onChange(-1),
        ),
        SizedBox(
          width: 44,
          child: Text(
            '$goals',
            textAlign: TextAlign.center,
            style: context.matchText.digits.copyWith(
              fontSize: 32,
              height: 1,
              color: NightMatchColors.right,
            ),
          ),
        ),
        _StepButton(
          symbol: '+',
          tooltip: l10n.matchesCardIncrementGoals(teamName),
          onPressed: () => onChange(1),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.symbol,
    required this.tooltip,
    required this.onPressed,
  });

  final String symbol;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    excludeSemantics: true,
    child: Material(
      color: NightMatchColors.raisedHigh,
      borderRadius: BorderRadius.circular(MatchRadius.small),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(MatchRadius.small),
        child: SizedBox.square(
          dimension: MatchSizes.touchTarget,
          child: Center(
            child: Text(
              symbol,
              style: context.matchText.button.copyWith(fontSize: 22),
            ),
          ),
        ),
      ),
    ),
  );
}
