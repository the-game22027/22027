import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/presentation/view_models/prediction_phase.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/double_toggle_row.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Your prediction" once it can no longer change, in the same card for every phase: the caption
/// says what happens to it (locked, live, finished, postponed, called off), the lines show the
/// score and the Man of the Match pick, and after full time the points the server sent.
class PredictionSummaryCard extends StatelessWidget {
  const PredictionSummaryCard({
    required this.details,
    required this.phase,
    super.key,
  });

  final HubMatchDetailsBundle details;
  final PredictionPhase phase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final match = details.match;
    final own = details.ownPrediction;
    final caption = switch (phase) {
      PredictionPhase.open => l10n.matchDetailsLocksAtKickoff,
      PredictionPhase.locked => l10n.matchDetailsCaptionLocked,
      PredictionPhase.live => l10n.matchDetailsCaptionLive,
      PredictionPhase.finished => l10n.matchDetailsCaptionFinished,
      PredictionPhase.postponed => l10n.matchDetailsCaptionPostponed,
      PredictionPhase.calledOff => l10n.matchDetailsCaptionCalledOff,
    };
    return DetailsCard(
      title: l10n.matchDetailsYourPredictionTitle,
      caption: caption,
      trailing: own?.isDouble ?? false
          ? Pill(
              label: l10n.predictionsDoubleTag,
              color: NightMatchColors.accent,
              background: NightMatchColors.accent.withValues(alpha: 0.14),
            )
          : null,
      child: own == null
          ? Text(
              l10n.matchDetailsPredictionNone,
              style: context.matchText.label.copyWith(
                color: NightMatchColors.muted,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Line(
                  label: l10n.matchDetailsScorePredictionLine,
                  value: formatNamedScorePick(
                    homeName: match.homeTeam.name,
                    awayName: match.awayTeam.name,
                    homeGoals: own.homeGoals,
                    awayGoals: own.awayGoals,
                    l10n: l10n,
                  ),
                ),
                if (details.findPlayerName(own.motmPlayerId) case final name?)
                  _Line(
                    label: l10n.matchDetailsMotmPredictionLine,
                    value: name,
                  ),
                if (phase == PredictionPhase.finished)
                  _Line(
                    label: l10n.matchDetailsPointsLine,
                    value: switch (own.points) {
                      final points? => l10n.predictionsPointsEarnedPill(points),
                      null => l10n.matchDetailsPointsPending,
                    },
                    isQuiet: own.points == null,
                  ),
                if (own.isDouble && phase != PredictionPhase.calledOff)
                  Padding(
                    padding: const EdgeInsets.only(top: MatchSpacing.medium),
                    child: Row(
                      children: [
                        const DoubleMark(color: NightMatchColors.accent),
                        const SizedBox(width: MatchSpacing.medium),
                        Expanded(
                          child: Text(
                            l10n.matchDetailsDoubleOnLocked,
                            style: context.matchText.caption.copyWith(
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

/// A label and its value on one line; both wrap instead of being cut.
class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.isQuiet = false});

  final String label;
  final String value;
  final bool isQuiet;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 44),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: NightMatchColors.faintLine)),
    ),
    padding: const EdgeInsets.symmetric(vertical: MatchSpacing.small),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: context.matchText.caption.copyWith(fontSize: 13),
          ),
        ),
        const SizedBox(width: MatchSpacing.medium),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.matchText.label.copyWith(
              fontWeight: FontWeight.w600,
              color: isQuiet ? NightMatchColors.muted : NightMatchColors.accent,
            ),
          ),
        ),
      ],
    ),
  );
}
