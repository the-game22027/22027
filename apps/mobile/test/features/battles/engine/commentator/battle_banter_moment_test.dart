import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/presentation/view_models/commentator/battle_banter_moment.dart';

BattleBanterInput duel({
  required int myScore,
  required int rivalScore,
  int myScoreBeforeRound = 0,
  int rivalScoreBeforeRound = 0,
  List<int> roundPointsSoFar = const [],
  int roundsPlayed = 1,
  bool isNextRoundLastOfSegment = false,
}) {
  return BattleBanterInput(
    myScore: myScore,
    myScoreBeforeRound: myScoreBeforeRound,
    otherScores: [rivalScore],
    otherScoresBeforeRound: [rivalScoreBeforeRound],
    roundPointsSoFar: roundPointsSoFar,
    roundsPlayed: roundsPlayed,
    isNextRoundLastOfSegment: isNextRoundLastOfSegment,
  );
}

BattleBanterInput room({
  required int myScore,
  required List<int> otherScores,
  List<int> roundPointsSoFar = const [20],
  int roundsPlayed = 1,
}) {
  return BattleBanterInput(
    myScore: myScore,
    myScoreBeforeRound: myScore,
    otherScores: otherScores,
    otherScoresBeforeRound: otherScores,
    roundPointsSoFar: roundPointsSoFar,
    roundsPlayed: roundsPlayed,
    isNextRoundLastOfSegment: false,
  );
}

void main() {
  group('oneRoundWorthOf', () {
    test('no values gives null', () {
      expect(oneRoundWorthOf(const []), isNull);
      expect(oneRoundWorthOf(const [0, 0]), isNull);
    });

    test('one positive value is the worth', () {
      expect(oneRoundWorthOf(const [30]), 30);
    });

    test('odd count takes the middle positive value', () {
      expect(oneRoundWorthOf(const [10, 30, 20]), 20);
    });

    test('even count takes the lower middle value', () {
      expect(oneRoundWorthOf(const [10, 20, 30, 40]), 20);
    });

    test('zeros are ignored', () {
      expect(oneRoundWorthOf(const [0, 10, 0, 30, 20]), 20);
    });
  });

  group('pickBattleBanterMoment duel', () {
    test('comeback beats lastRound when the lead flips', () {
      final moment = pickBattleBanterMoment(
        duel(
          myScore: 50,
          rivalScore: 40,
          myScoreBeforeRound: 10,
          rivalScoreBeforeRound: 30,
          roundPointsSoFar: const [30],
          isNextRoundLastOfSegment: true,
        ),
      );
      expect(moment, BattleBanterMoment.comeback);
    });

    test('lastRound when the gap is within one round worth', () {
      final moment = pickBattleBanterMoment(
        duel(
          myScore: 40,
          rivalScore: 50,
          myScoreBeforeRound: 30,
          rivalScoreBeforeRound: 40,
          roundPointsSoFar: const [20],
          isNextRoundLastOfSegment: true,
        ),
      );
      expect(moment, BattleBanterMoment.lastRound);
    });

    test('lastRound always applies when the worth is null', () {
      final moment = pickBattleBanterMoment(
        duel(
          myScore: 10,
          rivalScore: 500,
          roundPointsSoFar: const [0],
          isNextRoundLastOfSegment: true,
        ),
      );
      expect(moment, BattleBanterMoment.lastRound);
    });

    test('losingBig when the gap is two round worths or more', () {
      final moment = pickBattleBanterMoment(
        duel(
          myScore: 10,
          rivalScore: 50,
          myScoreBeforeRound: 5,
          rivalScoreBeforeRound: 20,
          roundPointsSoFar: const [20],
        ),
      );
      expect(moment, BattleBanterMoment.losingBig);
    });

    test('losing when behind but inside two round worths', () {
      final moment = pickBattleBanterMoment(
        duel(myScore: 30, rivalScore: 40, roundPointsSoFar: const [20]),
      );
      expect(moment, BattleBanterMoment.losing);
    });

    test('level when the scores are tied', () {
      final moment = pickBattleBanterMoment(
        duel(myScore: 30, rivalScore: 30, roundPointsSoFar: const [0]),
      );
      expect(moment, BattleBanterMoment.level);
    });

    test('winningBig when the gap is two round worths or more', () {
      final moment = pickBattleBanterMoment(
        duel(myScore: 70, rivalScore: 30, roundPointsSoFar: const [20]),
      );
      expect(moment, BattleBanterMoment.winningBig);
    });

    test('winning when ahead but inside two round worths', () {
      final moment = pickBattleBanterMoment(
        duel(myScore: 40, rivalScore: 30, roundPointsSoFar: const [20]),
      );
      expect(moment, BattleBanterMoment.winning);
    });

    test('a null worth never gives a big moment', () {
      final ahead = pickBattleBanterMoment(
        duel(myScore: 500, rivalScore: 0, roundPointsSoFar: const [0]),
      );
      final behind = pickBattleBanterMoment(
        duel(myScore: 0, rivalScore: 500, roundPointsSoFar: const [0]),
      );
      expect(ahead, BattleBanterMoment.winning);
      expect(behind, BattleBanterMoment.losing);
    });

    test('no round played gives null', () {
      final moment = pickBattleBanterMoment(
        duel(myScore: 10, rivalScore: 20, roundsPlayed: 0),
      );
      expect(moment, isNull);
    });
  });

  group('pickBattleBanterMoment room', () {
    test('first alone is winning', () {
      expect(
        pickBattleBanterMoment(room(myScore: 50, otherScores: [10, 20])),
        BattleBanterMoment.winning,
      );
    });

    test('last alone is losing', () {
      expect(
        pickBattleBanterMoment(room(myScore: 5, otherScores: [10, 20])),
        BattleBanterMoment.losing,
      );
    });

    test('tied for first is level', () {
      expect(
        pickBattleBanterMoment(room(myScore: 50, otherScores: [50, 10])),
        BattleBanterMoment.level,
      );
    });

    test('in the middle is level', () {
      expect(
        pickBattleBanterMoment(room(myScore: 20, otherScores: [10, 50])),
        BattleBanterMoment.level,
      );
    });
  });
}
