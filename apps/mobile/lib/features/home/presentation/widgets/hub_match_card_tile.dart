import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/match_card.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/prediction_phase.dart';
import 'package:the_game/features/home/presentation/widgets/hub_match_card_footer.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Adapts one [HubMatch] and optional [HubOwnPrediction] to [MatchCard], by the match's
/// [PredictionPhase]: open, locked, live, finished, postponed or called off.
class HubMatchCardTile extends StatelessWidget {
  const HubMatchCardTile({
    required this.match,
    required this.nowUtc,
    required this.onAdjustPrediction,
    required this.onTap,
    this.ownPrediction,
    this.isEmbedded = false,
    super.key,
  });

  final HubMatch match;
  final HubOwnPrediction? ownPrediction;
  final DateTime nowUtc;
  final void Function({required bool isHome, required int delta})
  onAdjustPrediction;
  final VoidCallback onTap;
  final bool isEmbedded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final own = ownPrediction;
    final phase = findPredictionPhase(match, nowUtc);
    final rawTime = formatMatchKickoffTime(match.kickoffAt, l10n);
    final played = ('${match.score?.home ?? 0}', '${match.score?.away ?? 0}');
    final (
      state,
      kickoffLabel,
      pillLabel,
      (homeText, awayText),
    ) = switch (phase) {
      PredictionPhase.open when own != null => (
        MatchCardState.predicted,
        rawTime,
        l10n.matchesCardPredictedPill,
        ('${own.homeGoals}', '${own.awayGoals}'),
      ),
      PredictionPhase.open => (
        MatchCardState.open,
        rawTime,
        l10n.matchesCardOpenPill,
        ('–', '–'),
      ),
      PredictionPhase.locked => (
        MatchCardState.locked,
        rawTime,
        l10n.matchesCardLockedPill,
        ('–', '–'),
      ),
      PredictionPhase.live => (
        MatchCardState.live,
        rawTime,
        l10n.matchesCardLivePill('${match.liveMinute ?? 45}'),
        played,
      ),
      PredictionPhase.finished => (
        MatchCardState.finished,
        rawTime,
        l10n.matchesCardFinishedPill,
        played,
      ),
      PredictionPhase.postponed => (
        MatchCardState.postponed,
        l10n.matchesKickoffWas(rawTime),
        l10n.matchesCardPostponedPill,
        ('–', '–'),
      ),
      PredictionPhase.calledOff => (
        MatchCardState.cancelled,
        l10n.matchesKickoffWas(rawTime),
        l10n.matchesCardCancelledPill,
        ('–', '–'),
      ),
    };
    final canEdit = phase == PredictionPhase.open;
    final isMissedPrediction =
        own == null &&
        (phase == PredictionPhase.locked ||
            phase == PredictionPhase.live ||
            phase == PredictionPhase.finished);
    VoidCallback? step({required bool isHome, required int delta}) =>
        canEdit ? () => onAdjustPrediction(isHome: isHome, delta: delta) : null;

    return MatchCard(
      state: state,
      homeName: match.homeTeam.name,
      awayName: match.awayTeam.name,
      homeCode: match.homeTeam.badgeCode,
      awayCode: match.awayTeam.badgeCode,
      homeCrestUrl: match.homeTeam.crestUrl,
      awayCrestUrl: match.awayTeam.crestUrl,
      kickoffLabel: kickoffLabel,
      pillLabel: pillLabel,
      homeScoreText: homeText,
      awayScoreText: awayText,
      versusLabel: l10n.matchesCardVersus,
      footerText: buildMatchCardFooter(
        phase: phase,
        match: match,
        own: own,
        nowUtc: nowUtc,
        l10n: l10n,
      ),
      footerColor: isMissedPrediction ? NightMatchColors.wrong : null,
      plusHomeTooltip: l10n.matchesCardIncrementGoals(match.homeTeam.name),
      minusHomeTooltip: l10n.matchesCardDecrementGoals(match.homeTeam.name),
      plusAwayTooltip: l10n.matchesCardIncrementGoals(match.awayTeam.name),
      minusAwayTooltip: l10n.matchesCardDecrementGoals(match.awayTeam.name),
      onIncrementHome: step(isHome: true, delta: 1),
      onDecrementHome: step(isHome: true, delta: -1),
      onIncrementAway: step(isHome: false, delta: 1),
      onDecrementAway: step(isHome: false, delta: -1),
      onTap: onTap,
      isEmbedded: isEmbedded,
    );
  }
}
