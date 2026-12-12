import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/points_flight_overlay.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';

/// Games UX pass §10.1: a round's points pop in the middle and fly onto the scorer's score,
/// which counts up only once they land.
void main() {
  testWidgets('the points fly to the bar, which counts up when they land', (
    tester,
  ) async {
    final harness = await _pumpBattle(tester);
    expect(_shownScores(tester), ['0', '0']);

    await _receiveRoundResult(tester, harness);
    expect(find.text('+14'), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
    expect(_shownScores(tester), ['0', '0'], reason: 'held back in flight');

    await tester.pump(const Duration(milliseconds: 900));
    expect(_shownScores(tester), ['0', '0'], reason: 'still in the air');

    // A flight starts counting on its first frame; then the bar counts up (300 ms).
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('+14'), findsNothing);
    expect(find.text('+3'), findsNothing);
    expect(_shownScores(tester), ['3', '14']);
  });

  testWidgets('the points pop in the middle, over the frosted bar', (
    tester,
  ) async {
    final harness = await _pumpBattle(tester);
    await _receiveRoundResult(tester, harness);
    // The first frame starts the flight; half a second in, the number holds in the middle.
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(
      find.byType(PointsFlightOverlay),
      matchesGoldenFile('goldens/points_flight_popped.png'),
    );
  });

  testWidgets('with reduced motion the bar shows the new score at once', (
    tester,
  ) async {
    final harness = await _pumpBattle(tester, isMotionReduced: true);
    await _receiveRoundResult(tester, harness);
    expect(find.text('+14'), findsNothing);
    expect(_shownScores(tester), ['3', '14']);
  });
}

/// The two scores in the bar, as their texts, smallest first.
List<String> _shownScores(WidgetTester tester) => [
  for (final score in ['0', '3', '14'])
    for (final _ in tester.widgetList(find.text(score))) score,
];

Future<BattleSessionHarness> _pumpBattle(
  WidgetTester tester, {
  bool isMotionReduced = false,
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final harness = BattleSessionHarness();
  final container = await harness.createContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildNightMatchTheme(),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            disableAnimations: isMotionReduced,
          ),
          child: Consumer(
            builder: (context, ref, _) {
              final battle = ref.watch(battleSessionProvider).battle;
              if (battle == null) return const SizedBox.shrink();
              return PointsFlightOverlay(
                battle: battle,
                child: Scaffold(
                  body: Stack(
                    children: [
                      const Positioned.fill(
                        child: ColoredBox(color: NightMatchColors.pitchNight),
                      ),
                      Column(children: [BattleBarOfState(battle: battle)]),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
  await _receive(tester, harness, 'battle:found', 1, {
    'gameType': 'GRID',
    'mode': 'MATCHMAKING',
    'players': [humanPlayerJson, botPlayerJson],
    'youParticipantId': 'p-human',
    'config': {'roundCount': 3},
    'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
  });
  await _receive(tester, harness, 'battle:started', 2, {
    'startedAt': '2026-11-12T10:00:03.000Z',
    'players': [humanPlayerJson, botPlayerJson],
  });
  return harness;
}

Future<void> _receiveRoundResult(
  WidgetTester tester,
  BattleSessionHarness harness,
) async {
  harness.socket.receive(
    'round:result',
    battleEnvelope('round:result', 3, {
      'roundNo': 1,
      'questionId': 'q-1',
      'winnerParticipantIds': ['p-human'],
      'reveal': <String, Object?>{},
      'points': [
        {'participantId': 'p-human', 'points': 14},
        {'participantId': 'p-bot', 'points': 3},
      ],
      'scores': [
        {'participantId': 'p-human', 'score': 14},
        {'participantId': 'p-bot', 'score': 3},
      ],
    }),
  );
  // The event, the frame that holds the points back, then the frame with the flights.
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

Future<void> _receive(
  WidgetTester tester,
  BattleSessionHarness harness,
  String type,
  int seq,
  Map<String, Object?> data,
) async {
  harness.socket.receive(type, battleEnvelope(type, seq, data));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}
