import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';

import '../../support/battle_session_harness.dart';
import 'one_two_sample_names.dart';
import 'one_two_screen_fixtures.dart';

void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';

    Future<void> shows(
      WidgetTester tester,
      String name, {
      OneTwoRound? round,
      List<RoundEnded> finished = const [],
    }) async {
      await pumpOneTwoScreen(
        tester,
        BattleSessionHarness(),
        buildOneTwoBattleState(
          isArabic: isAr,
          currentRound: round,
          finishedRounds: finished,
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/one_two_${name}_$lang.png'),
      );
    }

    // Karim dropped "scored in a match where Ramos scored" with Messi (`OneTwoResult`, won).
    RoundEnded rivalDropped(int roundNo) => buildOneTwoEnded(
      isAr,
      roundNo: roundNo,
      chain: oneTwoSampleChain(isAr),
      missed: const {
        'participantId': 'p-bot',
        'reason': 'WRONG',
        'passType': 'SCORED_IN_SAME_MATCH',
      },
      examples: const ['ronaldo', 'marcelo', 'carrasco'],
      winners: const ['p-human'],
    );

    // The screen remembers what a missed text matched from the closed round (`oneTwo:missed`).
    OneTwoRound closedRound(int roundNo, String missedId) => OneTwoRound(
      roundNo: roundNo,
      seed: oneTwoName('bale', isAr),
      ball: oneTwoName('ramos', isAr),
      passerId: 'p-human',
      phase: OneTwoPhase.closed,
      missedEntity: oneTwoName(missedId, isAr),
    );

    testWidgets('OneTwoPlay opening ($lang)', (tester) async {
      await shows(
        tester,
        'opening',
        round: buildOneTwoRound(
          isAr,
          offer: const ['FACED_IN_FINAL', 'SCORED_IN_SAME_MATCH'],
          deadline: DateTime.utc(2026, 11, 12, 10, 0, 5),
        ),
      );
    });

    testWidgets('OneTwoMyPass ($lang)', (tester) async {
      await shows(
        tester,
        'my_pass',
        round: buildOneTwoRound(
          isAr,
          chainLength: 2,
          offer: const [
            'FACED_IN_FINAL',
            'SCORED_IN_SAME_MATCH',
            'ASSIST_RECEIVED',
          ],
        ),
      );
    });

    testWidgets('OneTwoRivalPass ($lang)', (tester) async {
      await shows(
        tester,
        'rival_pass',
        round: buildOneTwoRound(
          isAr,
          chainLength: 1,
          passerId: 'p-bot',
          offer: const [
            'FACED_IN_FINAL',
            'SCORED_IN_SAME_MATCH',
            'SCORED_AGAINST',
          ],
        ),
      );
    });

    testWidgets('OneTwoReceive ($lang)', (tester) async {
      await shows(
        tester,
        'receive',
        round: buildOneTwoRound(
          isAr,
          chainLength: 1,
          passerId: 'p-bot',
          phase: OneTwoPhase.answering,
          passType: 'SCORED_IN_SAME_MATCH',
          deadline: DateTime.utc(2026, 11, 12, 10, 0, 8),
        ),
      );
    });

    testWidgets('OneTwoRivalAnswering after a random pass ($lang)', (
      tester,
    ) async {
      await shows(
        tester,
        'rival_answering',
        round: buildOneTwoRound(
          isAr,
          chainLength: 2,
          phase: OneTwoPhase.answering,
          passType: 'FACED_IN_FINAL',
          deadline: DateTime.utc(2026, 11, 12, 10, 0, 7),
          isPassRandom: true,
        ),
      );
    });

    testWidgets('OneTwoResult, the rival dropped it ($lang)', (tester) async {
      await shows(
        tester,
        'result_won',
        round: closedRound(1, 'messi'),
        finished: [rivalDropped(1)],
      );
    });

    testWidgets('OneTwoBurned ($lang)', (tester) async {
      await shows(
        tester,
        'burned',
        round: closedRound(2, 'bale'),
        finished: [
          rivalDropped(1),
          buildOneTwoEnded(
            isAr,
            roundNo: 2,
            chain: oneTwoSampleChain(isAr, length: 1),
            missed: const {
              'participantId': 'p-human',
              'reason': 'BURNED',
              'passType': 'FACED_IN_FINAL',
            },
            examples: const ['ronaldo', 'ramos'],
            winners: const ['p-bot'],
          ),
        ],
      );
    });

    testWidgets('OneTwoResult, a dead end ($lang)', (tester) async {
      await shows(
        tester,
        'dead_end',
        finished: [
          rivalDropped(1),
          buildOneTwoEnded(
            isAr,
            roundNo: 2,
            seed: 'vinicius',
            chain: oneTwoDeadEndChain(isAr),
            endReason: 'DEAD_END',
          ),
        ],
      );
    });
  }
}
