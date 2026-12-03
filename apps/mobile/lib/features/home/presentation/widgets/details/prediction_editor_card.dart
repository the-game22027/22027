import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/match_prediction_draft.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Your prediction" before kickoff: a goal stepper per team and the save button
/// (`MidDetailsNextUpcoming`).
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
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _GoalStepper(
                  goals: draft.homeGoals,
                  teamName: match.homeTeam.name,
                  onChange: (delta) =>
                      onChangeGoals(isHome: true, delta: delta),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MatchSpacing.medium,
                  ),
                  child: Text(
                    '-',
                    style: context.matchText.digits.copyWith(
                      fontSize: 28,
                      color: NightMatchColors.disabled,
                    ),
                  ),
                ),
                _GoalStepper(
                  goals: draft.awayGoals,
                  teamName: match.awayTeam.name,
                  onChange: (delta) =>
                      onChangeGoals(isHome: false, delta: delta),
                ),
              ],
            ),
          ),
          const SizedBox(height: MatchSpacing.small),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                match.homeTeam.name,
                style: context.matchText.caption.copyWith(fontSize: 12),
              ),
              Text(
                match.awayTeam.name,
                style: context.matchText.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.medium),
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
      children: [
        _StepButton(
          symbol: '−',
          tooltip: l10n.matchesCardDecrementGoals(teamName),
          onPressed: () => onChange(-1),
        ),
        SizedBox(
          width: 48,
          child: Text(
            '$goals',
            textAlign: TextAlign.center,
            style: context.matchText.digits.copyWith(
              fontSize: 44,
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
