import 'package:the_game/features/battles/games/thread/domain/models/thread_reveal.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The short name of a hop (`08` §17.4) under a revealed answer; an unknown hop shows nothing.
String describeThreadHop(String hop, AppLocalizations l10n) => switch (hop) {
  'FINAL_WINNER' => l10n.threadHopFinalWinner,
  'FINAL_OPPONENT' => l10n.threadHopFinalOpponent,
  'FIRST_SCORER' => l10n.threadHopFirstScorer,
  'LAST_SCORER' => l10n.threadHopLastScorer,
  'ASSIST' => l10n.threadHopAssist,
  'CAPTAIN' => l10n.threadHopCaptain,
  'SCORED_IN_FINAL_AGAINST' => l10n.threadHopScoredInFinalAgainst,
  'NATIONALITY' => l10n.threadHopNationality,
  'FIRST_CLUB' => l10n.threadHopFirstClub,
  'BIGGEST_FEE_BUYER' => l10n.threadHopBiggestFeeBuyer,
  _ => '',
};

/// Who took the thread, as the server decided: "الخيط ليك", "الخيط لكريم" or "تعادل".
String describeThreadWinner(
  ThreadReveal reveal,
  String youId,
  String rivalName,
  AppLocalizations l10n,
) => reveal.winnerIds.contains(youId)
    ? l10n.threadWonByYou
    : reveal.winnerIds.isEmpty
    ? l10n.threadDraw
    : l10n.threadWonByRival(rivalName);

/// How the thread ended: who got to the end first and where the other one was, or, when time
/// ran out, who was in the higher room.
String describeThreadEnding(
  ThreadReveal reveal, {
  required String youId,
  required String rivalId,
  required String rivalName,
  required AppLocalizations l10n,
}) {
  String place(int room) => room >= reveal.roomCount
      ? l10n.threadEndFlag
      : l10n.threadRoomName(room + 1);
  final youWon = reveal.winnerIds.contains(youId);
  if (reveal.winnerIds.isEmpty) {
    return l10n.threadResultTimeUpDraw(place(reveal.findRoomReachedBy(youId)));
  }
  if (!reveal.wasFinished) {
    return youWon
        ? l10n.threadResultTimeUpYou
        : l10n.threadResultTimeUpRival(rivalName);
  }
  return youWon
      ? l10n.threadResultYouFirst(
          rivalName,
          place(reveal.findRoomReachedBy(rivalId)),
        )
      : l10n.threadResultRivalFirst(
          rivalName,
          place(reveal.findRoomReachedBy(youId)),
        );
}
