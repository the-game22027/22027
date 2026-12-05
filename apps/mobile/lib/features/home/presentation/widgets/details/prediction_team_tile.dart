import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One side of the match-details score picker: crest, full team name (never trimmed) and goal stepper.
class PredictionTeamTile extends StatelessWidget {
  const PredictionTeamTile({
    required this.team,
    required this.goals,
    required this.onChange,
    super.key,
  });

  final HubTeam team;
  final int goals;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.large),
      border: Border.all(color: NightMatchColors.faintLine),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: MatchSpacing.small - 2,
        vertical: MatchSpacing.medium,
      ),
      child: Column(
        children: [
          NetworkCrest(code: team.badgeCode, imageUrl: team.crestUrl, size: 36),
          const SizedBox(height: 6),
          Text(
            team.name,
            textAlign: TextAlign.center,
            style: context.matchText.label.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          const Spacer(),
          const SizedBox(height: MatchSpacing.medium),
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
      children: [
        _StepButton(
          symbol: '−',
          tooltip: l10n.matchesCardDecrementGoals(teamName),
          onPressed: () => onChange(-1),
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '$goals',
                textAlign: TextAlign.center,
                style: context.matchText.digits.copyWith(
                  fontSize: 30,
                  height: 1,
                  color: NightMatchColors.right,
                ),
              ),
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
        child: SizedBox(
          width: 40,
          height: MatchSizes.touchTarget,
          child: Center(
            child: Text(
              symbol,
              style: context.matchText.button.copyWith(fontSize: 20),
            ),
          ),
        ),
      ),
    ),
  );
}
