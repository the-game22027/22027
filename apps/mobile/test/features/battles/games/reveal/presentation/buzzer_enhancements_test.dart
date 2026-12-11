import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/match_found_view.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_reducer.dart';
import 'package:the_game/features/battles/games/reveal/presentation/views/buzzer_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../support/battle_session_harness.dart';
import '../../../support/battle_state_helpers.dart';
import 'buzzer_states.dart';

Widget _app(Widget child, {Locale locale = const Locale('ar')}) => MaterialApp(
  theme: buildNightMatchTheme(),
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: child),
);

void main() {
  testWidgets(
    'MatchFoundView says room ready for rooms, opponent found for random',
    (tester) async {
      final harness = BattleSessionHarness();
      final container = await harness.createContainer();
      BattleState foundBattle(String mode) => createBattleStateFromFound(
        event('battle:found', 1, {...buzzerFoundData(), 'mode': mode})
            as BattleFound,
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _app(MatchFoundView(battle: foundBattle('ROOM'))),
        ),
      );
      await tester.pump();
      expect(find.text('الأوضة جاهزة!'), findsOneWidget);
      expect(find.text('لقينالك خصم!'), findsNothing);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _app(MatchFoundView(battle: foundBattle('MATCHMAKING'))),
        ),
      );
      await tester.pump();
      expect(find.text('لقينالك خصم!'), findsOneWidget);
    },
  );

  testWidgets(
    'Buzzer shows typed wrong text live and all player answers on result',
    (tester) async {
      final harness = BattleSessionHarness();
      final container = await harness.createContainer();
      final found = createBattleStateFromFound(
        event('battle:found', 1, buzzerFoundData()) as BattleFound,
      );
      final wrongTextBattle = applyAll(found, [
        for (final (type, seq, data) in buzzedEvents('p-bot'))
          event(type, seq, data),
        event('round:wrong', 8, {
          'roundNo': 1,
          'participantId': 'p-bot',
          'timedOut': false,
          'answer': {'text': 'ابو تريكة'},
        }),
        event('round:resumed', 9, {'roundNo': 1, 'nextClueAt': null}),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _app(BuzzerScreen(battle: wrongTextBattle)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Bot Karim داس وقال ابو تريكة… غلط'), findsOneWidget);

      final resultBattle = applyAll(found, [
        for (final (type, seq, data) in revealingEvents())
          event(type, seq, data),
        event('round:result', 7, {
          'roundNo': 1,
          'questionId': 'q-1',
          'winnerParticipantIds': ['p-bot'],
          'reveal': {
            'steps': ['سجل هاتريك', 'في النهائي'],
            'answer': {'entityId': 'e-hurst', 'name': 'جيف هيرست'},
            'playerAnswers': {
              'p-human': {'text': 'ابو تريكة'},
              'p-bot': {'entityId': 'e-hurst', 'name': 'جيف هيرست'},
            },
          },
          'points': [
            {'participantId': 'p-human', 'points': 0},
            {'participantId': 'p-bot', 'points': 14},
          ],
          'scores': [
            {'participantId': 'p-human', 'score': 0},
            {'participantId': 'p-bot', 'score': 14},
          ],
        }),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _app(BuzzerScreen(battle: resultBattle)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('قلت: ابو تريكة'), findsOneWidget);
      expect(find.text('قال: جيف هيرست'), findsOneWidget);
    },
  );
}
