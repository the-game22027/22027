import 'package:the_game/features/battles/games/one_two/domain/models/one_two_reveal.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The short label of a pass type (`08` §15.4) on its chip; an unknown code shows as it is.
String describePassChip(String passType, AppLocalizations l10n) =>
    switch (passType) {
      'FACED_IN_FINAL' => l10n.oneTwoPassChipFacedInFinal,
      'FACED_IN_KNOCKOUT' => l10n.oneTwoPassChipFacedInKnockout,
      'SCORED_IN_SAME_MATCH' => l10n.oneTwoPassChipScoredInSameMatch,
      'ASSIST_GIVEN' => l10n.oneTwoPassChipAssistGiven,
      'ASSIST_RECEIVED' => l10n.oneTwoPassChipAssistReceived,
      'SCORED_AGAINST' => l10n.oneTwoPassChipScoredAgainst,
      'CONCEDED_TO' => l10n.oneTwoPassChipConcededTo,
      'WON_FINAL_WITH' => l10n.oneTwoPassChipWonFinalWith,
      'BEAT_IN_FINAL' => l10n.oneTwoPassChipBeatInFinal,
      'LOST_FINAL_TO' => l10n.oneTwoPassChipLostFinalTo,
      'BEAT_CLUB_IN_FINAL' => l10n.oneTwoPassChipBeatClubInFinal,
      'LOST_FINAL_TO_CLUB' => l10n.oneTwoPassChipLostFinalToClub,
      'SCORED_FOR_IN_FINAL' => l10n.oneTwoPassChipScoredForInFinal,
      'FINAL_SCORER_FOR' => l10n.oneTwoPassChipFinalScorerFor,
      'SCORED_AGAINST_IN_FINAL' => l10n.oneTwoPassChipScoredAgainstInFinal,
      'CONCEDED_IN_FINAL_TO' => l10n.oneTwoPassChipConcededInFinalTo,
      _ => passType,
    };

/// The question a pass type asks about [ball] ("لاعب واجه راموس في نهائي"). Each type has two
/// wordings, taken in turn by [passNo], so the questions do not read the same every pass while
/// both players still read the same words.
String describePassQuestion(
  String passType,
  String ball,
  AppLocalizations l10n, {
  int passNo = 0,
}) {
  final isAlternate = passNo.isOdd;
  return switch (passType) {
    'FACED_IN_FINAL' when isAlternate => l10n.oneTwoAskFacedInFinalAlt(ball),
    'FACED_IN_FINAL' => l10n.oneTwoAskFacedInFinal(ball),
    'FACED_IN_KNOCKOUT' when isAlternate => l10n.oneTwoAskFacedInKnockoutAlt(
      ball,
    ),
    'FACED_IN_KNOCKOUT' => l10n.oneTwoAskFacedInKnockout(ball),
    'SCORED_IN_SAME_MATCH' when isAlternate =>
      l10n.oneTwoAskScoredInSameMatchAlt(ball),
    'SCORED_IN_SAME_MATCH' => l10n.oneTwoAskScoredInSameMatch(ball),
    'ASSIST_GIVEN' when isAlternate => l10n.oneTwoAskAssistGivenAlt(ball),
    'ASSIST_GIVEN' => l10n.oneTwoAskAssistGiven(ball),
    'ASSIST_RECEIVED' when isAlternate => l10n.oneTwoAskAssistReceivedAlt(ball),
    'ASSIST_RECEIVED' => l10n.oneTwoAskAssistReceived(ball),
    'SCORED_AGAINST' when isAlternate => l10n.oneTwoAskScoredAgainstAlt(ball),
    'SCORED_AGAINST' => l10n.oneTwoAskScoredAgainst(ball),
    'CONCEDED_TO' when isAlternate => l10n.oneTwoAskConcededToAlt(ball),
    'CONCEDED_TO' => l10n.oneTwoAskConcededTo(ball),
    'WON_FINAL_WITH' when isAlternate => l10n.oneTwoAskWonFinalWithAlt(ball),
    'WON_FINAL_WITH' => l10n.oneTwoAskWonFinalWith(ball),
    'BEAT_IN_FINAL' when isAlternate => l10n.oneTwoAskBeatInFinalAlt(ball),
    'BEAT_IN_FINAL' => l10n.oneTwoAskBeatInFinal(ball),
    'LOST_FINAL_TO' when isAlternate => l10n.oneTwoAskLostFinalToAlt(ball),
    'LOST_FINAL_TO' => l10n.oneTwoAskLostFinalTo(ball),
    'BEAT_CLUB_IN_FINAL' when isAlternate => l10n.oneTwoAskBeatClubInFinalAlt(
      ball,
    ),
    'BEAT_CLUB_IN_FINAL' => l10n.oneTwoAskBeatClubInFinal(ball),
    'LOST_FINAL_TO_CLUB' when isAlternate => l10n.oneTwoAskLostFinalToClubAlt(
      ball,
    ),
    'LOST_FINAL_TO_CLUB' => l10n.oneTwoAskLostFinalToClub(ball),
    'SCORED_FOR_IN_FINAL' when isAlternate => l10n.oneTwoAskScoredForInFinalAlt(
      ball,
    ),
    'SCORED_FOR_IN_FINAL' => l10n.oneTwoAskScoredForInFinal(ball),
    'FINAL_SCORER_FOR' when isAlternate => l10n.oneTwoAskFinalScorerForAlt(
      ball,
    ),
    'FINAL_SCORER_FOR' => l10n.oneTwoAskFinalScorerFor(ball),
    'SCORED_AGAINST_IN_FINAL' when isAlternate =>
      l10n.oneTwoAskScoredAgainstInFinalAlt(ball),
    'SCORED_AGAINST_IN_FINAL' => l10n.oneTwoAskScoredAgainstInFinal(ball),
    'CONCEDED_IN_FINAL_TO' when isAlternate =>
      l10n.oneTwoAskConcededInFinalToAlt(ball),
    'CONCEDED_IN_FINAL_TO' => l10n.oneTwoAskConcededInFinalTo(ball),
    _ => passType,
  };
}

/// The reason a receiver missed, as the reveal box says it.
String describeMissReason(String reason, AppLocalizations l10n) =>
    switch (reason) {
      'BURNED' => l10n.oneTwoWhyBurned,
      'TIME_UP' => l10n.oneTwoWhyTimeUp,
      _ => l10n.oneTwoWhyWrong,
    };

/// "You lead 2-0 · one rally to go", "Level 1-1", "Karim leads 2-1": the rallies won so far.
String describeRallyScore({
  required int mine,
  required int theirs,
  required int? target,
  required bool wasNoWinner,
  required String rivalName,
  required AppLocalizations l10n,
}) {
  if (mine == theirs) return l10n.oneTwoTied(mine, theirs);
  if (mine < theirs) return l10n.oneTwoRivalLeading(rivalName, theirs, mine);
  final lead = wasNoWinner
      ? l10n.oneTwoStillLeading(mine, theirs)
      : l10n.oneTwoLeading(mine, theirs);
  return target != null && target - mine == 1
      ? '$lead · ${l10n.oneTwoOneMore}'
      : lead;
}

/// The headline of a rally's reveal: who dropped it, a dead end, or a 20-pass rally.
String describeRallyHeadline(
  OneTwoReveal reveal, {
  required String youId,
  required String rivalName,
  required AppLocalizations l10n,
}) => switch (reveal.endReason) {
  OneTwoEndReason.deadEnd => l10n.oneTwoDeadEnd,
  OneTwoEndReason.maxPasses => l10n.oneTwoMaxPasses(reveal.chain.length),
  _ when reveal.miss?.participantId == youId =>
    reveal.miss?.reason == 'BURNED'
        ? l10n.oneTwoYouBurned(rivalName)
        : l10n.oneTwoYouMissed(rivalName),
  OneTwoEndReason.missed => l10n.oneTwoRivalMissed(rivalName),
  OneTwoEndReason.forfeit =>
    reveal.winnerIds.contains(youId)
        ? l10n.oneTwoRallyYours
        : l10n.oneTwoRallyTheirs(rivalName),
};

/// The line under the headline: the pass that was dropped, or why nobody took the rally.
String describeRallySummary(
  OneTwoReveal reveal, {
  required String youId,
  required String rivalName,
  required AppLocalizations l10n,
}) {
  switch (reveal.endReason) {
    case OneTwoEndReason.deadEnd:
      return l10n.oneTwoDeadEndLine(reveal.lastBall.name);
    case OneTwoEndReason.maxPasses:
      return l10n.oneTwoMaxPassesLine(reveal.chain.length);
    case OneTwoEndReason.missed || OneTwoEndReason.forfeit:
      final miss = reveal.miss;
      if (miss == null) return '';
      final question = describePassQuestion(
        miss.passType,
        reveal.lastBall.name,
        l10n,
      );
      return miss.participantId == youId
          ? l10n.oneTwoRivalPassed(rivalName, question)
          : l10n.oneTwoYouPassed(question);
  }
}
