import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/mines/presentation/views/mines_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../support/battle_fixtures.dart';
import '../../../support/battle_session_harness.dart';
import 'mines_events.dart';
import 'mines_states.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  /// The screen over a live session fed through the fake socket, so commands go out.
  Future<void> pumpLiveMines(WidgetTester tester, List<RawEvent> events) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final container = await harness.createContainer();
    harness.socket.changeStatus(BattleSocketStatus.connected);
    // The clock sync on connect finishes first; a battle arriving during it would be resynced.
    await tester.pump();
    harness.socket.receive(
      'battle:found',
      battleEnvelope('battle:found', 1, minesFoundData()),
    );
    for (final (type, seq, data) in events) {
      harness.socket.receive(type, battleEnvelope(type, seq, data));
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Consumer(
            builder: (context, ref, _) {
              final battle = ref.watch(battleSessionProvider).battle;
              return battle == null
                  ? const SizedBox.shrink()
                  : MinesScreen(battle: battle);
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> typeAndSend(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
  }

  testWidgets('a name typed while burying is sent as mines:bury', (
    tester,
  ) async {
    await pumpLiveMines(tester, minesStartEvents());
    await typeAndSend(tester, 'كامافينجا');
    expect(harness.socket.sentEventNames, contains('mines:bury'));
  });

  testWidgets('a name typed on your turn is sent as mines:answer', (
    tester,
  ) async {
    await pumpLiveMines(tester, myTurnEvents());
    await typeAndSend(tester, 'تيو هرنانديز');
    expect(harness.socket.sentEventNames, contains('mines:answer'));
    expect(harness.socket.sentEventNames, isNot(contains('mines:scan')));
  });

  testWidgets('with the detector armed, the name is sent as mines:scan', (
    tester,
  ) async {
    await pumpLiveMines(tester, myTurnEvents());
    await tester.tap(find.byKey(const Key('mines-detector-toggle')));
    await tester.pump();
    await typeAndSend(tester, 'زيدان');
    expect(harness.socket.sentEventNames, contains('mines:scan'));
    expect(harness.socket.sentEventNames, isNot(contains('mines:answer')));
  });
}
