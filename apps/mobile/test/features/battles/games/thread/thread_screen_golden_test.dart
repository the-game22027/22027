import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_round.dart';

import '../../support/battle_session_harness.dart';
import 'thread_screen_fixtures.dart';

void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';

    Future<void> shows(
      WidgetTester tester,
      String name, {
      ThreadRound? round,
      List<RoundEnded> finished = const [],
      List<SegmentResult>? results,
    }) async {
      await pumpThreadScreen(
        tester,
        BattleSessionHarness(),
        buildThreadBattleState(
          isArabic: isAr,
          currentRound: round,
          finishedRounds: finished,
          segmentResults: results,
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/thread_${name}_$lang.png'),
      );
    }

    testWidgets('ThreadPlay opening ($lang)', (tester) async {
      await shows(tester, 'opening', round: buildThreadRound(isAr));
    });

    testWidgets('ThreadPlay room 2 with the hint letter ($lang)', (
      tester,
    ) async {
      await shows(
        tester,
        'room2',
        round: buildThreadRound(
          isAr,
          myRoom: 1,
          rivalRoom: 1,
          letter: isAr ? 'إ' : 'I',
        ),
      );
    });

    testWidgets('ThreadLocked ($lang)', (tester) async {
      await shows(
        tester,
        'locked',
        round: buildThreadRound(
          isAr,
          myRoom: 2,
          rivalRoom: 2,
          lockedUntil: DateTime.utc(2026, 11, 12, 10, 0, 3),
          rivalLockedUntil: DateTime.utc(2026, 11, 12, 10, 0, 2),
          rivalWrong: 1,
        ),
      );
    });

    testWidgets('ThreadRivalAhead ($lang)', (tester) async {
      await shows(
        tester,
        'rival_ahead',
        round: buildThreadRound(isAr, myRoom: 2, rivalRoom: 3, rivalWrong: 1),
      );
    });

    testWidgets('ThreadJump ($lang)', (tester) async {
      await shows(
        tester,
        'jump',
        round: buildThreadRound(
          isAr,
          myRoom: 2,
          rivalRoom: 2,
          isJumping: true,
          jumpsLeft: 0,
        ),
      );
    });

    testWidgets('ThreadReveal ($lang)', (tester) async {
      await shows(
        tester,
        'reveal',
        finished: [buildThreadEnded(isAr, roundNo: 1, myRoom: 5, rivalRoom: 4)],
      );
    });

    testWidgets('ThreadResult ($lang)', (tester) async {
      await shows(
        tester,
        'result',
        finished: [
          buildThreadEnded(isAr, roundNo: 1, myRoom: 5, rivalRoom: 4),
          buildThreadEnded(
            isAr,
            roundNo: 2,
            myRoom: 3,
            rivalRoom: 5,
            winners: const ['p-bot'],
          ),
          buildThreadEnded(isAr, roundNo: 3, myRoom: 5, rivalRoom: 3),
        ],
        results: const [
          SegmentResult(
            participantId: 'p-human',
            points: 2,
            place: 1,
            placePoints: 3,
          ),
          SegmentResult(
            participantId: 'p-bot',
            points: 1,
            place: 2,
            placePoints: 0,
          ),
        ],
      );
    });
  }
}
