import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_card.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_round.dart';

import '../../support/battle_session_harness.dart';
import 'radar_result_fixtures.dart';
import 'radar_screen_fixtures.dart';

void main() {
  final hideDeadline = DateTime.utc(2026, 11, 12, 10, 0, 7);
  final huntDeadline = DateTime.utc(2026, 11, 12, 10, 0, 52);

  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';

    Future<void> shows(
      WidgetTester tester,
      String name, {
      RadarRound? round,
      List<RoundEnded> finished = const [],
    }) async {
      await pumpRadarScreen(
        tester,
        BattleSessionHarness(),
        buildRadarBattleState(
          isArabic: isAr,
          currentRound: round,
          finishedRounds: finished,
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/radar_${name}_$lang.png'),
      );
    }

    testWidgets('RadarDeal ($lang)', (tester) async {
      await shows(
        tester,
        'deal',
        round: RadarRound(
          roundNo: 1,
          cards: radarSampleDeal(isAr),
          hideDeadlineAt: hideDeadline,
          hiddenBy: const {'p-bot'},
        ),
      );
    });

    testWidgets('RadarDeal after you hid, the rival still choosing ($lang)', (
      tester,
    ) async {
      final cards = radarSampleDeal(isAr);
      await shows(
        tester,
        'deal_waiting',
        round: RadarRound(
          roundNo: 1,
          cards: cards,
          hideDeadlineAt: hideDeadline,
          hidden: cards[1],
          hiddenBy: const {'p-human'},
        ),
      );
    });

    RadarRound huntRound({bool hasScout = true, int guesses = 3}) => RadarRound(
      roundNo: 1,
      phase: RadarPhase.hunting,
      cards: radarSampleDeal(isAr),
      huntDeadlineAt: huntDeadline,
      hidden: radarSampleDeal(isAr)[1],
      hiddenBy: const {'p-human', 'p-bot'},
      scoutsLeft: hasScout ? 0 : 1,
      scout: hasScout
          ? RadarScout(
              axis: RadarAxis.nation,
              value: RadarValue.label(isAr ? 'السنغال' : 'Senegal'),
            )
          : null,
      guessesByParticipant: {
        'p-human': radarSampleGuesses(isAr).take(guesses).toList(),
        'p-bot': [
          radarSampleGuess('p-bot', 1, null, [
            ('N', 0, null),
            ('H', 0, null),
            ('M', 0, null),
            ('H', 0, null),
            ('H', 0, null),
            ('H', 0, null),
          ]),
          radarSampleGuess('p-bot', 2, null, [
            ('M', 0, null),
            ('M', 0, null),
            ('M', 0, null),
            ('N', 0, null),
            ('M', 0, null),
            ('H', 0, null),
          ]),
          radarSampleGuess('p-bot', 3, null, [
            ('N', 0, null),
            ('H', 0, null),
            ('N', 0, null),
            ('M', 0, null),
            ('H', 0, null),
            ('H', 0, null),
          ]),
        ],
      },
    );

    testWidgets('RadarHunt, scout used ($lang)', (tester) async {
      await shows(tester, 'hunt', round: huntRound());
    });

    testWidgets('RadarHunt, scout still to use ($lang)', (tester) async {
      await shows(
        tester,
        'hunt_scout_ready',
        round: huntRound(hasScout: false, guesses: 1),
      );
    });

    for (final outcome in const ['found', 'lost', 'nobody']) {
      testWidgets('RadarResult $outcome ($lang)', (tester) async {
        await shows(
          tester,
          'result_$outcome',
          finished: [buildRadarResultEnded(isArabic: isAr, outcome: outcome)],
        );
      });
    }
  }
}
