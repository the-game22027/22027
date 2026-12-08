import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/match_prediction_draft.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/double_toggle_row.dart';
import 'package:the_game/features/home/presentation/widgets/details/prediction_team_tile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Your prediction" before kickoff: the two score pickers side by side, the week's double, then
/// the save button or the saved confirmation.
class PredictionEditorCard extends StatelessWidget {
  const PredictionEditorCard({
    required this.match,
    required this.draft,
    required this.onChangeGoals,
    required this.onToggleDouble,
    required this.onSave,
    super.key,
  });

  final HubMatch match;
  final MatchPredictionDraft draft;
  final void Function({required bool isHome, required int delta}) onChangeGoals;
  final VoidCallback onToggleDouble;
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
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: PredictionTeamTile(
                    team: match.homeTeam,
                    goals: draft.homeGoals,
                    onChange: (delta) =>
                        onChangeGoals(isHome: true, delta: delta),
                  ),
                ),
                const SizedBox(width: MatchSpacing.small + 2),
                Expanded(
                  child: PredictionTeamTile(
                    team: match.awayTeam,
                    goals: draft.awayGoals,
                    onChange: (delta) =>
                        onChangeGoals(isHome: false, delta: delta),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: MatchSpacing.medium),
          DoubleToggleRow(isOn: draft.isDouble, onToggle: onToggleDouble),
          const SizedBox(height: MatchSpacing.medium),
          if (draft.isSaved)
            _SavedBanner(label: l10n.matchDetailsSavedPrediction)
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

class _SavedBanner extends StatelessWidget {
  const _SavedBanner({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.right.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      border: Border.all(color: NightMatchColors.right.withValues(alpha: 0.35)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: MatchSpacing.medium,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppIcon(
            AppIcons.circleCheck,
            size: 18,
            color: NightMatchColors.right,
          ),
          const SizedBox(width: MatchSpacing.small),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: context.matchText.label.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: NightMatchColors.right,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
