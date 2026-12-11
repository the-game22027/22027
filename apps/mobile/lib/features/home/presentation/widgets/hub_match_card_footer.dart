import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/prediction_phase.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The line under a match card: what happens to my pick in this [phase], with the double's tag.
/// Points are only what the server sent (P3.2); the app never works them out.
String buildMatchCardFooter({
  required PredictionPhase phase,
  required HubMatch match,
  required HubOwnPrediction? own,
  required DateTime nowUtc,
  required AppLocalizations l10n,
}) {
  final pick = own == null
      ? null
      : l10n.predictionsYourPickLabel(
          formatNamedScorePick(
            homeName: match.homeTeam.name,
            awayName: match.awayTeam.name,
            homeGoals: own.homeGoals,
            awayGoals: own.awayGoals,
            l10n: l10n,
          ),
        );
  final line = switch (phase) {
    PredictionPhase.open when own != null => l10n.matchesCardPredictedFooter(
      formatLockCountdown(match.kickoffAt, nowUtc, l10n),
    ),
    PredictionPhase.open => l10n.matchesCardOpenFooter,
    PredictionPhase.postponed when pick != null =>
      l10n.matchesCardPostponedFooter,
    PredictionPhase.postponed => l10n.matchesCardPostponedNoPickFooter,
    PredictionPhase.calledOff when pick != null =>
      l10n.matchesCardCancelledFooter,
    PredictionPhase.calledOff => l10n.matchesCardCancelledNoPickFooter,
    _ when pick == null => l10n.matchDetailsPredictionNone,
    PredictionPhase.locked => l10n.matchesFooterWaitingResult(pick),
    PredictionPhase.live => switch (match.friendsPredictedCount) {
      final count? => l10n.matchesLiveFriendsPredictedFooter(pick, count),
      null => pick,
    },
    PredictionPhase.finished => _finishedFooter(pick, own, l10n),
  };
  return own?.isDouble ?? false ? '$line · ${l10n.predictionsDoubleTag}' : line;
}

String _finishedFooter(
  String pick,
  HubOwnPrediction? own,
  AppLocalizations l10n,
) {
  final points = own?.points;
  if (points == null) return l10n.matchesFooterPointsPending(pick);
  final reason = predictionTierReason(l10n, own?.explanation);
  final pointsLine = reason == null
      ? l10n.predictionsPointsEarnedPill(points)
      : '${l10n.predictionsPointsEarnedPill(points)} ($reason)';
  // Isolated so the score and the points never swap places in Arabic.
  return '\u2068$pick\u2069 · \u2068$pointsLine\u2069';
}

/// The server's tier (DEC-01) as the reason the artboard shows after the points; unknown gives none.
String? predictionTierReason(AppLocalizations l10n, String? tier) =>
    switch (tier) {
      'EXACT_SCORE' => l10n.predictionsTierExactScore,
      'WINNER_AND_GOAL_DIFFERENCE' =>
        l10n.predictionsTierWinnerAndGoalDifference,
      'WINNER_ONLY' => l10n.predictionsTierWinnerOnly,
      'WRONG' => l10n.predictionsTierWrong,
      _ => null,
    };
