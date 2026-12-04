import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Your prediction once it is locked: the score and the Man of the Match pick while the match is
/// played (`DetailsNextLive`), and the verdict with the points after it (`DetailsNextFinished`).
class PredictionSummaryCard extends StatelessWidget {
  const PredictionSummaryCard({required this.details, super.key});

  final HubMatchDetailsBundle details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final match = details.match;
    final own = details.ownPrediction;
    if (own == null) {
      return SolidCard(
        child: Text(
          l10n.matchDetailsPredictionNone,
          style: context.matchText.caption,
        ),
      );
    }
    final pick = formatNamedScorePick(
      homeName: match.homeTeam.name,
      awayName: match.awayTeam.name,
      homeGoals: own.homeGoals,
      awayGoals: own.awayGoals,
      l10n: l10n,
    );
    final score = match.score;
    final isFinished = match.status == HubMatchStatus.finished && score != null;
    final isExact =
        isFinished &&
        score.home == own.homeGoals &&
        score.away == own.awayGoals;
    final motmName = _playerName(own.motmPlayerId);
    return SolidCard(
      isHighlighted: isExact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Line(
            label: l10n.matchDetailsScorePredictionLine,
            value: pick,
            trailing: own.points == null
                ? null
                : Pill(
                    label: l10n.predictionsPointsEarnedPill(own.points!),
                    color: NightMatchColors.onAccent,
                    background: NightMatchColors.accent,
                  ),
          ),
          if (isFinished) ...[
            const SizedBox(height: MatchSpacing.tiny),
            Text(
              isExact
                  ? l10n.matchDetailsPredictionExact
                  : l10n.matchDetailsPredictionMissed,
              style: context.matchText.title.copyWith(
                color: isExact
                    ? NightMatchColors.right
                    : NightMatchColors.muted,
              ),
            ),
          ],
          if (motmName != null) ...[
            const Divider(
              height: MatchSpacing.large,
              color: NightMatchColors.faintLine,
            ),
            _Line(label: l10n.matchDetailsMotmPredictionLine, value: motmName),
          ],
        ],
      ),
    );
  }

  String? _playerName(String? playerId) {
    if (playerId == null) return null;
    for (final lineup in details.lineups) {
      for (final player in [...lineup.starters, ...lineup.bench]) {
        if (player.playerId == playerId) return player.name;
      }
    }
    return null;
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.trailing});

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: context.matchText.caption.copyWith(fontSize: 13),
        ),
      ),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: context.matchText.label.copyWith(
            color: NightMatchColors.accent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      if (trailing case final widget?) ...[
        const SizedBox(width: MatchSpacing.small),
        widget,
      ],
    ],
  );
}
