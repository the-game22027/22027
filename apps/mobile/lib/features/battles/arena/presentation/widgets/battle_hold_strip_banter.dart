import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/commentator/battle_banter_lines.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/commentator/battle_banter_moment.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The commentator's scores for the hold before [hold]'s next round.
///
/// Totals before the round are the current totals minus the last finished
/// round's points. [BattleBanterInput.roundPointsSoFar] lists every player's
/// points in every finished round, in round order.
BattleBanterInput buildBattleHoldBanterInput(
  BattleState battle,
  BattleHold hold,
) {
  final myId = battle.youParticipantId;
  final others = [
    for (final player in battle.players)
      if (player.participantId != myId) player.participantId,
  ];
  final lastPoints =
      battle.finishedRounds.lastOrNull?.pointsByParticipant ?? const {};
  return BattleBanterInput(
    myScore: _scoreOf(battle, myId),
    myScoreBeforeRound: _scoreOf(battle, myId) - (lastPoints[myId] ?? 0),
    otherScores: [for (final id in others) _scoreOf(battle, id)],
    otherScoresBeforeRound: [
      for (final id in others) _scoreOf(battle, id) - (lastPoints[id] ?? 0),
    ],
    roundPointsSoFar: [
      for (final round in battle.finishedRounds)
        for (final points in round.pointsByParticipant.values) points,
    ],
    roundsPlayed: battle.finishedRounds.length,
    isNextRoundLastOfSegment: _isNextRoundLastOfSegment(battle, hold),
  );
}

/// The line in the middle of the hold strip: a commentator line, or null when
/// no round has finished yet.
String? findBattleHoldCommentatorLine(
  AppLocalizations l10n,
  BattleState battle,
  BattleHold hold,
) {
  final moment = pickBattleBanterMoment(
    buildBattleHoldBanterInput(battle, hold),
  );
  if (moment == null) return null;
  return pickBattleBanterLine(
    l10n,
    moment,
    battleId: battle.battleId,
    roundNo: hold.nextRoundNo,
  );
}

int _scoreOf(BattleState battle, String participantId) =>
    battle.scores[participantId] ?? 0;

/// True when [BattleHold.nextRoundNo] is the last round of the current segment.
///
/// The next round's place in the segment is one past
/// [BattleState.roundsStartedInSegment]. That place is the last when it equals
/// the segment's [BattleSegment.roundCount], and the server's round number
/// matches (rounds are contiguous from 1). With no segment list this cannot
/// be derived, so it is false.
bool _isNextRoundLastOfSegment(BattleState battle, BattleHold hold) {
  final index = battle.currentSegmentNo - 1;
  if (index < 0 || index >= battle.segments.length) return false;
  final roundCount = battle.segments[index].roundCount;
  final nextIndexInSegment = battle.roundsStartedInSegment + 1;
  if (roundCount <= 0 || nextIndexInSegment != roundCount) return false;
  final roundsBeforeSegment = battle.segments
      .take(index)
      .fold<int>(0, (sum, segment) => sum + segment.roundCount);
  return hold.nextRoundNo == roundsBeforeSegment + roundCount;
}
