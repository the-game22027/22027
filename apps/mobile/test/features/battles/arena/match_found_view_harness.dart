import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/match_found_view.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/battle_fixtures.dart';
import '../support/battle_session_harness.dart';

/// A signed-in session and a pumped [MatchFoundView] for the match-found tests.
class MatchFoundSession {
  MatchFoundSession(this.harness, this.container);

  final BattleSessionHarness harness;
  final ProviderContainer container;

  static Future<MatchFoundSession> open() async {
    final harness = BattleSessionHarness();
    return MatchFoundSession(harness, await harness.createContainer());
  }

  Future<void> pump(
    WidgetTester tester,
    Map<String, Object?> data, {
    Locale locale = const Locale('ar'),
    Size size = const Size(390, 844),
    double textScale = 1,
    bool disableAnimations = false,
    double devicePixelRatio = 1,
  }) async {
    container.read(battleSessionProvider);
    harness.socket.receive(
      'battle:found',
      battleEnvelope('battle:found', 1, data),
    );
    await tester.pump();
    final battle = container.read(battleSessionProvider).battle;
    final deliveredError = tester.takeException();
    if (deliveredError != null) throw deliveredError as Object;
    if (battle == null) {
      throw StateError('battle:found missed the session');
    }
    tester.view
      ..physicalSize = size * devicePixelRatio
      ..devicePixelRatio = devicePixelRatio;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildNightMatchTheme(),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: disableAnimations,
              textScaler: TextScaler.linear(textScale),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
          home: MatchFoundView(battle: battle),
        ),
      ),
    );
    await tester.pump();
  }
}

AppLocalizations matchFoundL10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(MatchFoundView)));

Map<String, Object?> matchFoundPayload(
  String mode,
  List<Map<String, Object?>> players,
  List<Map<String, Object?>> segments,
) => {
  'gameType': segments.first['gameType'],
  'mode': mode,
  'players': players,
  'youParticipantId': 'p-human',
  'segments': segments,
  'config': {'roundCount': segments.first['roundCount']},
  'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
};

List<Map<String, Object?>> matchFoundHumans({
  String me = 'أحمد',
  String rival = 'كريم',
}) => [_human('p-human', me, 1), _human('p-rival', rival, 2)];

List<Map<String, Object?>> matchFoundBotMatch({
  String me = 'أحمد',
  String rival = 'بوت كريم',
}) => [
  _human('p-human', me, 1),
  {
    'participantId': 'p-bot',
    'kind': 'BOT',
    'seat': 2,
    'bot': {'displayName': rival},
  },
];

Map<String, Object?> _human(String id, String name, int seat) => {
  'participantId': id,
  'kind': 'HUMAN',
  'seat': seat,
  'user': {'id': id, 'displayName': name, 'username': null},
};

const oneSegmentFound = [
  {'segmentNo': 1, 'gameType': 'BUZZER', 'roundCount': 4},
];

const threeSegmentsFound = [
  {'segmentNo': 1, 'gameType': 'BUZZER', 'roundCount': 3},
  {'segmentNo': 2, 'gameType': 'GRID', 'roundCount': 1},
  {'segmentNo': 3, 'gameType': 'VAULT', 'roundCount': 1},
];
