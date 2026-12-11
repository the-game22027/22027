import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/reveal/domain/events/reveal_events.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_feedback.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';

void main() {
  const round = RevealRound(
    roundNo: 1,
    answerKind: RoundAnswerKind('PLAYER'),
    stepCount: 6,
  );
  final myWrongAnswer = WrongAnswerGiven(
    serverTime: DateTime.utc(2026, 11, 12, 10),
    battleId: 'b-1',
    seq: 8,
    roundNo: 1,
    participantId: 'p-human',
    hasTimedOut: false,
  );
  const revealing = BuzzerRevealing(round);
  const answering = BuzzerAnswering(round);
  const rivalAnswering = BuzzerRivalAnswering(round, 'p-bot');
  final lockedOut = BuzzerLockedOut(round, myWrongAnswer: myWrongAnswer);

  BuzzerFeedback? find(
    BuzzerMoment before,
    BuzzerMoment after, {
    BuzzPressStatus pressStatus = BuzzPressStatus.idle,
  }) => findBuzzerFeedback(
    before: before,
    after: after,
    pressStatus: pressStatus,
  );

  test('round:buzzed naming me is my buzz, once', () {
    expect(find(revealing, answering), BuzzerFeedback.myBuzz);
    expect(find(answering, answering), isNull);
  });

  test('round:buzzed naming the rival: a thud, or a lost race after my press, '
      'told once', () {
    expect(find(revealing, rivalAnswering), BuzzerFeedback.rivalBuzz);
    expect(
      find(
        revealing,
        rivalAnswering,
        pressStatus: BuzzPressStatus.waitingForServer,
      ),
      BuzzerFeedback.lostTheRace,
    );
    expect(
      find(revealing, rivalAnswering, pressStatus: BuzzPressStatus.lostTheRace),
      isNull,
      reason: 'the BUZZ_TAKEN ack already told it',
    );
    expect(find(rivalAnswering, rivalAnswering), isNull);
  });

  test('round:wrong naming me after my buzz is my wrong answer', () {
    expect(find(answering, lockedOut), BuzzerFeedback.myWrong);
    expect(find(revealing, lockedOut), isNull, reason: 'a resync, not news');
  });

  test('a clue or the round\'s end plays nothing here', () {
    expect(find(revealing, revealing), isNull);
    expect(find(answering, const BuzzerWaiting()), isNull);
  });
}
