/// The buzzer screen in a phone-sized app, as the arena shows it: in one route, so the screen
/// keeps its state while the battle moves on.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/reveal/presentation/views/buzzer_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../support/battle_fixtures.dart';
import '../../../support/battle_session_harness.dart';
import 'buzzer_states.dart';

Widget _buildApp(
  ProviderContainer container,
  Widget home, {
  Locale locale = const Locale('ar'),
  bool isMotionReduced = false,
}) => UncontrolledProviderScope(
  container: container,
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildNightMatchTheme(),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: isMotionReduced),
      child: child!,
    ),
    home: home,
  ),
);

void _usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

/// [home] in the phone-sized app, over a signed-in session that has no battle of its own.
Future<void> pumpBuzzerApp(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('ar'),
  bool isMotionReduced = false,
}) async {
  _usePhoneScreen(tester);
  final container = await BattleSessionHarness().createContainer();
  await tester.pumpWidget(
    _buildApp(
      container,
      home,
      locale: locale,
      isMotionReduced: isMotionReduced,
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

/// The screen over [battle]; set the returned notifier's value to move the battle on.
Future<ValueNotifier<BattleState>> pumpBuzzerScreen(
  WidgetTester tester,
  BattleState battle, {
  Locale locale = const Locale('ar'),
  bool isMotionReduced = false,
}) async {
  final shown = ValueNotifier(battle);
  await pumpBuzzerApp(
    tester,
    ValueListenableBuilder<BattleState>(
      valueListenable: shown,
      builder: (context, battle, _) => BuzzerScreen(battle: battle),
    ),
    locale: locale,
    isMotionReduced: isMotionReduced,
  );
  return shown;
}

/// The screen over a live session fed through [harness]'s fake socket, so commands go out and
/// acks come back.
Future<void> pumpLiveBuzzer(
  WidgetTester tester,
  BattleSessionHarness harness,
  List<RawEvent> events,
) async {
  _usePhoneScreen(tester);
  final container = await harness.createContainer();
  harness.socket.changeStatus(BattleSocketStatus.connected);
  // The clock sync on connect finishes first; a battle arriving during it would be resynced.
  await tester.pump();
  receiveBuzzerEvents(harness, [
    ('battle:found', 1, buzzerFoundData()),
    ...events,
  ]);
  await tester.pumpWidget(
    _buildApp(
      container,
      Consumer(
        builder: (context, ref, _) {
          final battle = ref.watch(battleSessionProvider).battle;
          return battle == null
              ? const SizedBox.shrink()
              : BuzzerScreen(battle: battle);
        },
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

void receiveBuzzerEvents(BattleSessionHarness harness, List<RawEvent> events) {
  for (final (type, seq, data) in events) {
    harness.socket.receive(type, battleEnvelope(type, seq, data));
  }
}

Future<void> expectBuzzerGolden(String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/buzzer_$name.png'),
);
