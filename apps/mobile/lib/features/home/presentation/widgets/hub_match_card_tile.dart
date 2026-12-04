import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/match_card.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Adapts one [HubMatch] and optional [HubOwnPrediction] to [MatchCard].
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
    final rawTime = formatMatchKickoffTime(match.kickoffAt, l10n);
    final ownPick = ownPrediction == null
        ? null
        : l10n.predictionsYourPickLabel(
            formatNamedScorePick(
              homeName: match.homeTeam.name,
              awayName: match.awayTeam.name,
              homeGoals: ownPrediction!.homeGoals,
              awayGoals: ownPrediction!.awayGoals,
              l10n: l10n,
            ),
          );

    final (
      state,
      kickoffLabel,
      pillLabel,
      homeText,
      awayText,
      footer,
    ) = switch (match.status) {
      HubMatchStatus.postponed => (
        MatchCardState.postponed,
        l10n.matchesKickoffWas(rawTime),
        l10n.matchesCardPostponedPill,
        '–',
        '–',
        l10n.matchesCardPostponedFooter,
      ),
      HubMatchStatus.cancelled || HubMatchStatus.abandoned => (
        MatchCardState.cancelled,
        l10n.matchesKickoffWas(rawTime),
        l10n.matchesCardCancelledPill,
        '–',
        '–',
        l10n.matchesCardCancelledFooter,
      ),
      HubMatchStatus.live => (
        MatchCardState.live,
        rawTime,
        l10n.matchesCardLivePill('${match.liveMinute ?? 45}'),
        '${match.score?.home ?? 0}',
        '${match.score?.away ?? 0}',
        _liveFooter(ownPick, match.friendsPredictedCount, l10n),
      ),
      HubMatchStatus.finished => (
        MatchCardState.finished,
        rawTime,
        l10n.matchesCardFinishedPill,
        '${match.score?.home ?? 0}',
        '${match.score?.away ?? 0}',
        _finishedFooter(ownPick, ownPrediction?.points, l10n),
      ),
      _ when ownPrediction != null => (
        MatchCardState.predicted,
        rawTime,
        l10n.matchesCardPredictedPill,
        '${ownPrediction!.homeGoals}',
        '${ownPrediction!.awayGoals}',
        l10n.matchesCardPredictedFooter(
          formatLockCountdown(match.kickoffAt, nowUtc, l10n),
        ),
      ),
      _ => (
        MatchCardState.open,
        rawTime,
        l10n.matchesCardOpenPill,
        '–',
        '–',
        l10n.matchesCardOpenFooter,
      ),
    };

    final canEdit =
        match.isPredictable &&
        (state == MatchCardState.open || state == MatchCardState.predicted);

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
      footerText: footer,
      plusHomeTooltip: l10n.matchesCardIncrementGoals(match.homeTeam.name),
      minusHomeTooltip: l10n.matchesCardDecrementGoals(match.homeTeam.name),
      plusAwayTooltip: l10n.matchesCardIncrementGoals(match.awayTeam.name),
      minusAwayTooltip: l10n.matchesCardDecrementGoals(match.awayTeam.name),
      onIncrementHome: canEdit
          ? () => onAdjustPrediction(isHome: true, delta: 1)
          : null,
      onDecrementHome: canEdit
          ? () => onAdjustPrediction(isHome: true, delta: -1)
          : null,
      onIncrementAway: canEdit
          ? () => onAdjustPrediction(isHome: false, delta: 1)
          : null,
      onDecrementAway: canEdit
          ? () => onAdjustPrediction(isHome: false, delta: -1)
          : null,
      onTap: onTap,
      isEmbedded: isEmbedded,
    );
  }

  String _liveFooter(
    String? ownPick,
    int? friendsCount,
    AppLocalizations l10n,
  ) {
    if (ownPick != null && friendsCount != null) {
      return l10n.matchesLiveFriendsPredictedFooter(ownPick, friendsCount);
    }
    return ownPick ?? l10n.predictionsNoPickYet;
  }

  String _finishedFooter(String? ownPick, int? points, AppLocalizations l10n) {
    if (ownPick == null) return l10n.predictionsNoPickYet;
    if (points == null) return ownPick;
    return '$ownPick · ${l10n.predictionsPointsEarnedPill(points)}';
  }
}
