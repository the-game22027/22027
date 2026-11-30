import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/views/exclusive_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../support/battle_session_harness.dart';
import '../../../support/fake_battle_socket_connection.dart';

/// The server clock of the goldens: 8 seconds before the pick deadline of the artboard.
final exclusiveNow = DateTime.utc(2026, 11, 30, 12);

const exclusiveRoomRules = {
  'roundCount': 5,
  'pickMs': 10000,
  'writeMs': 25000,
  'revealStepMs': 650,
};

/// The room of the artboards: me, Ahmed, Karim and Youssef.
BattleState buildExclusiveRoom({
  required bool isArabic,
  Map<String, int> scores = const {
    'me': 0,
    'ahmed': 0,
    'karim': 0,
    'youssef': 0,
  },
  BattleCompleted? completion,
}) {
  BattlePlayer player(String id, int seat, String ar, String en) =>
      BattlePlayer(
        participantId: id,
        kind: BattlePlayerKind.human,
        seat: seat,
        displayName: isArabic ? ar : en,
      );
  return BattleState(
    battleId: 'b-1',
    gameType: GameType.exclusive,
    isRoomBattle: true,
    players: [
      player('me', 1, 'محمد عادل', 'Mohamed Adel'),
      player('ahmed', 2, 'أحمد', 'Ahmed'),
      player('karim', 3, 'كريم', 'Karim'),
      player('youssef', 4, 'يوسف', 'Youssef'),
    ],
    youParticipantId: 'me',
    publicConfig: exclusiveRoomRules,
    phase: completion == null ? BattlePhase.inProgress : BattlePhase.completed,
    roundsStartedInSegment: 1,
    scores: scores,
    completion: completion,
    lastSeq: 5,
  );
}

/// Pumps [screen] on a 390 × 844 phone with a fake socket and a fixed device clock.
Future<void> pumpExclusiveScreen(
  WidgetTester tester,
  Widget screen, {
  required Locale locale,
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        battleSocketConnectionProvider.overrideWithValue(
          FakeBattleSocketConnection(),
        ),
        deviceClockProvider.overrideWithValue(() => exclusiveNow),
      ],
      child: MaterialApp(
        theme: buildNightMatchTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

/// The six rows of the `ExclusiveReveal` artboard, with this room's ids.
const artboardRevealJson = {
  'list': 1,
  'title': 'قايمة إسبانيا · كأس العالم 2010',
  'rows': [
    {
      'kind': 'CLASH',
      'entity': {'name': 'إنييستا'},
      'participantIds': ['me', 'ahmed'],
      'points': {'me': 0, 'ahmed': 0},
    },
    {
      'kind': 'EXCLUSIVE',
      'entity': {'name': 'فالديس'},
      'participantIds': ['me'],
      'points': {'me': 2},
    },
    {
      'kind': 'BURNED',
      'entity': {'name': 'كاسياس'},
      'participantIds': ['karim'],
      'points': {'karim': 0},
    },
    {
      'kind': 'READ_HIT',
      'entity': {'name': 'كاسياس'},
      'participantIds': ['me'],
      'targetId': 'karim',
      'points': {'me': 3},
    },
    {
      'kind': 'WRONG',
      'entity': {'name': 'ميسي'},
      'participantIds': ['youssef'],
      'points': {'youssef': -1},
    },
    {
      'kind': 'EXCLUSIVE',
      'entity': {'name': 'بيدرو'},
      'participantIds': ['ahmed'],
      'points': {'ahmed': 2},
    },
  ],
  'unsaid': [
    {'name': 'تشافي'},
  ],
};

/// A live session (fake socket) showing [ExclusiveScreen] for whatever battle it holds.
Future<ProviderContainer> pumpLiveExclusiveScreen(
  WidgetTester tester,
  BattleSessionHarness harness, {
  Locale locale = const Locale('en'),
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  // The harness waits on real event queues, which a widget test's fake clock never runs.
  final container = (await tester.runAsync(() async {
    final container = await harness.createContainer();
    await harness.receiveBattleFound(container);
    return container;
  }))!;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildNightMatchTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(
          builder: (context, ref, _) {
            final battle = ref.watch(
              battleSessionProvider.select((session) => session.battle),
            );
            return battle == null
                ? const SizedBox()
                : ExclusiveScreen(battle: battle);
          },
        ),
      ),
    ),
  );
  return container;
}
