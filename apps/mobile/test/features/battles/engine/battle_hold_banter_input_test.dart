import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_banter.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';

/// One 1v1 after two rounds: totals, the round just played, and the last round
/// of a three-round segment (round 3 is next).
void main() {
  test('maps a 1v1 after two rounds', () {
    const me = 'p-me';
    const rival = 'p-rival';
    final battle = BattleState(
      battleId: 'battle-1',
      gameType: GameType.buzzer,
      isRoomBattle: false,
      players: const [
        BattlePlayer(
          participantId: me,
          kind: BattlePlayerKind.human,
          seat: 1,
          displayName: 'Alice',
        ),
        BattlePlayer(
          participantId: rival,
          kind: BattlePlayerKind.bot,
          seat: 2,
          displayName: 'Karim',
        ),
      ],
      youParticipantId: me,
      publicConfig: const {},
      phase: BattlePhase.inProgress,
      lastSeq: 6,
      scores: const {me: 30, rival: 20},
      segments: const [
        BattleSegment(segmentNo: 1, gameType: GameType.buzzer, roundCount: 3),
      ],
      currentSegmentNo: 1,
      roundsStartedInSegment: 2,
      finishedRounds: [
        _round(1, {me: 10, rival: 20}),
        _round(2, {me: 20, rival: 0}),
      ],
    );

    final input = buildBattleHoldBanterInput(
      battle,
      BattleHold(nextRoundNo: 3, deadlineAt: DateTime.utc(2026, 11, 12)),
    );

    expect(input.myScore, 30);
    expect(input.myScoreBeforeRound, 10);
    expect(input.otherScores, [20]);
    expect(input.otherScoresBeforeRound, [20]);
    expect(input.roundPointsSoFar, [10, 20, 20, 0]);
    expect(input.roundsPlayed, 2);
    expect(input.isNextRoundLastOfSegment, isTrue);
  });
}

RoundEnded _round(int roundNo, Map<String, int> points) => RoundEnded(
  serverTime: DateTime.utc(2026, 11, 12),
  battleId: 'battle-1',
  seq: roundNo,
  roundNo: roundNo,
  questionId: 'q-$roundNo',
  winnerParticipantIds: const [],
  reveal: const {},
  pointsByParticipant: points,
  scores: const [],
);
