import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';
import 'package:the_game/features/battles/games/vault/presentation/views/vault_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../support/fake_battle_socket_connection.dart';

final _now = DateTime.utc(2026, 11, 12, 10, 0, 0);

const _arQuestions = [
  'بأي رقم قميص لعب محمود تريزيجيه مع منتخب مصر في دور الـ16 كأس الأمم الإفريقية 2025؟',
  'بأي رقم قميص لعب آرون وان بيساكا مع منتخب الكونغو الديمقراطية في دور الـ16؟',
  'كم هدفًا سجل كاسبر دولبرغ في مرمى ويلز في دور الـ16 أمم أوروبا 2020؟',
  'كم هدفًا سجل هاريس سيفيروفيتش في مرمى فرنسا في دور الـ16 أمم أوروبا 2020؟',
];

const _enQuestions = [
  'What shirt number did Trezeguet wear for Egypt in the AFCON 2025 Round of 16?',
  'What shirt number did Wan-Bissaka wear for DR Congo in the Round of 16?',
  'How many goals did Kasper Dolberg score against Wales at Euro 2020?',
  'How many goals did Haris Seferovic score against France at Euro 2020?',
];

BattleState _battle({
  required bool isArabic,
  VaultRound? round,
  List<RoundEnded> finished = const [],
  int myScore = 0,
}) => BattleState(
  battleId: 'b-1',
  gameType: GameType.vault,
  isRoomBattle: false,
  players: [
    BattlePlayer(
      participantId: 'p-me',
      kind: BattlePlayerKind.human,
      seat: 1,
      displayName: isArabic ? 'محمد عادل' : 'Mohamed Adel',
    ),
    BattlePlayer(
      participantId: 'p-rival',
      kind: BattlePlayerKind.human,
      seat: 2,
      displayName: isArabic ? 'كريم سامي' : 'Karim Samy',
    ),
  ],
  youParticipantId: 'p-me',
  publicConfig: const {},
  segments: const [
    BattleSegment(segmentNo: 1, gameType: GameType.buzzer, roundCount: 3),
    BattleSegment(segmentNo: 2, gameType: GameType.grid, roundCount: 1),
    BattleSegment(segmentNo: 3, gameType: GameType.vault, roundCount: 3),
  ],
  currentSegmentNo: 3,
  roundsStartedInSegment: 1,
  phase: BattlePhase.inProgress,
  currentRound: round,
  finishedRounds: finished,
  scores: {'p-me': myScore, 'p-rival': 0},
  lastSeq: 5,
);

Future<void> _pumpGolden(
  WidgetTester tester, {
  required Locale locale,
  required BattleState battle,
  required String golden,
  List<String>? initialValues,
  List<String>? initialQuestions,
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  final socket = FakeBattleSocketConnection();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        battleSocketConnectionProvider.overrideWithValue(socket),
        deviceClockProvider.overrideWithValue(() => _now),
      ],
      child: MaterialApp(
        theme: buildNightMatchTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: VaultScreen(
          battle: battle,
          initialValues: initialValues,
          initialQuestions: initialQuestions,
        ),
      ),
    ),
  );
  await tester.pump();
  // Long enough for the result's entrance (headline, digits, then rows) to settle.
  await tester.pump(const Duration(milliseconds: 2500));

  await expectLater(find.byType(VaultScreen), matchesGoldenFile(golden));
}

void main() {
  for (final (code, qs) in [('ar', _arQuestions), ('en', _enQuestions)]) {
    final locale = Locale(code);
    final isAr = code == 'ar';

    testWidgets('VaultPlay golden ($code)', (tester) async {
      final round = VaultRound(
        roundNo: 1,
        questions: qs,
        slotCount: 4,
        roundDeadlineAt: _now.add(const Duration(seconds: 92)),
        nextLeakAt: _now.add(const Duration(seconds: 12)),
        triesByParticipant: const {'p-rival': 2},
      );
      await _pumpGolden(
        tester,
        locale: locale,
        battle: _battle(isArabic: isAr, round: round),
        initialValues: const ['7', '', '', ''],
        golden: 'goldens/vault_play_$code.png',
      );
    });

    testWidgets('VaultLeak golden ($code)', (tester) async {
      final round = VaultRound(
        roundNo: 1,
        questions: qs,
        slotCount: 4,
        roundDeadlineAt: _now.add(const Duration(seconds: 73)),
        nextLeakAt: _now.add(const Duration(seconds: 15)),
        leakedAnswers: const [VaultLeakedAnswer(position: 2, answer: 2)],
        triesByParticipant: const {'p-rival': 2},
      );
      await _pumpGolden(
        tester,
        locale: locale,
        battle: _battle(isArabic: isAr, round: round),
        golden: 'goldens/vault_leak_$code.png',
      );
    });

    testWidgets('VaultLocked golden ($code)', (tester) async {
      final round = VaultRound(
        roundNo: 1,
        questions: qs,
        slotCount: 4,
        roundDeadlineAt: _now.add(const Duration(seconds: 85)),
        nextLeakAt: _now.add(const Duration(seconds: 10)),
        yourLockedUntil: _now.add(const Duration(seconds: 3)),
        triesByParticipant: const {'p-me': 1, 'p-rival': 2},
      );
      await _pumpGolden(
        tester,
        locale: locale,
        battle: _battle(isArabic: isAr, round: round),
        golden: 'goldens/vault_locked_$code.png',
      );
    });

    testWidgets('VaultOpened golden ($code)', (tester) async {
      final ended = RoundEnded(
        serverTime: _now,
        battleId: 'b-1',
        seq: 9,
        roundNo: 1,
        questionId: 'q-1',
        winnerParticipantIds: const ['p-me'],
        reveal: const {
          'code': [7, 2, 2, 2],
          'outcome': 'OPENED',
          'openedBy': 'p-me',
        },
        pointsByParticipant: const {'p-me': 1, 'p-rival': 0},
        scores: const [
          ParticipantScore(participantId: 'p-me', score: 1),
          ParticipantScore(participantId: 'p-rival', score: 0),
        ],
      );
      await _pumpGolden(
        tester,
        locale: locale,
        battle: _battle(isArabic: isAr, finished: [ended], myScore: 1),
        initialQuestions: qs,
        golden: 'goldens/vault_opened_$code.png',
      );
    });
  }
}
