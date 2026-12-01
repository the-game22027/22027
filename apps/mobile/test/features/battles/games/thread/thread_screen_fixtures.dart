import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_round.dart';
import 'package:the_game/features/battles/games/thread/presentation/views/thread_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_session_harness.dart';

/// The artboard's thread (`ThreadPlay`, the 2015 final), in the viewer's language.
List<(String, String, String)> threadSampleRooms(bool isAr) => isAr
    ? const [
        ('FINAL_WINNER', 'مين كسب نهائي دوري أبطال أوروبا 2015؟', 'برشلونة'),
        ('FIRST_SCORER', 'مين جاب أول جول ليهم الليلة دي؟', 'إيفان راكيتيتش'),
        ('ASSIST', 'مين صنع له الجول ده؟', 'أندريس إنييستا'),
        (
          'SCORED_IN_FINAL_AGAINST',
          'جاب جول في نهائي كأس العالم 2010.. في مين؟',
          'هولندا',
        ),
        ('NATIONALITY', 'من أنهي بلد؟', 'إسبانيا'),
      ]
    : const [
        (
          'FINAL_WINNER',
          'Who won the 2015 Champions League final?',
          'Barcelona',
        ),
        (
          'FIRST_SCORER',
          'Who scored their first goal that night?',
          'Ivan Rakitić',
        ),
        ('ASSIST', 'Who set that goal up?', 'Andrés Iniesta'),
        (
          'SCORED_IN_FINAL_AGAINST',
          'He scored in the 2010 World Cup final.. against whom?',
          'Netherlands',
        ),
        ('NATIONALITY', 'Which country is he from?', 'Spain'),
      ];

/// The jump question from room 3, as the generator writes it.
String threadSampleJump(bool isAr) => isAr
    ? 'اللي صنع الجول ده جاب جول في نهائي كأس العالم 2010.. في مين؟'
    : 'The player who set up that goal scored in the 2010 World Cup final.. against whom?';

ThreadRound buildThreadRound(
  bool isAr, {
  int myRoom = 0,
  int rivalRoom = 0,
  bool isJumping = false,
  int jumpsLeft = 1,
  DateTime? lockedUntil,
  DateTime? rivalLockedUntil,
  int rivalWrong = 0,
  String? letter,
}) => ThreadRound(
  roundNo: 1,
  roomCount: 5,
  roundDeadlineAt: DateTime.utc(2026, 11, 12, 10, 2, 30),
  jumpsLeft: jumpsLeft,
  yourRoom: ThreadRoomView(
    room: myRoom,
    question: isJumping
        ? threadSampleJump(isAr)
        : threadSampleRooms(isAr)[myRoom].$2,
    isJumping: isJumping,
    // The jump question asks for the next room's answer, so it shows that room's hop.
    hop: threadSampleRooms(isAr)[isJumping ? myRoom + 1 : myRoom].$1,
    letter: letter,
  ),
  roomsByParticipant: {'p-human': myRoom, 'p-bot': rivalRoom},
  yourLockedUntil: lockedUntil,
  lockedUntilByParticipant: {'p-bot': ?rivalLockedUntil},
  wrongAnswersByParticipant: {'p-bot': rivalWrong},
);

RoundEnded buildThreadEnded(
  bool isAr, {
  required int roundNo,
  required int myRoom,
  required int rivalRoom,
  List<String> winners = const ['p-human'],
}) => RoundEnded(
  serverTime: DateTime.utc(2026, 11, 12, 10, 1, 12),
  battleId: 'b-thread',
  seq: 20 + roundNo,
  roundNo: roundNo,
  questionId: 'q-thread-$roundNo',
  winnerParticipantIds: winners,
  reveal: {
    'rooms': [
      for (final (index, (hop, question, answer)) in threadSampleRooms(
        isAr,
      ).indexed)
        {
          'room': index,
          'hop': hop,
          'question': question,
          'answer': {'entityId': 'e-$index', 'name': answer},
        },
    ],
    'reached': {'p-human': myRoom, 'p-bot': rivalRoom},
  },
  pointsByParticipant: {for (final id in winners) id: 1},
  scores: const [],
);

BattleState buildThreadBattleState({
  required bool isArabic,
  CurrentRound? currentRound,
  List<RoundEnded> finishedRounds = const [],
  List<SegmentResult>? segmentResults,
}) => BattleState(
  battleId: 'b-thread',
  gameType: GameType.thread,
  isRoomBattle: false,
  players: [
    BattlePlayer(
      participantId: 'p-human',
      kind: BattlePlayerKind.human,
      seat: 1,
      displayName: isArabic ? 'أنت' : 'You',
    ),
    BattlePlayer(
      participantId: 'p-bot',
      kind: BattlePlayerKind.bot,
      seat: 2,
      displayName: isArabic ? 'كريم' : 'Karim',
    ),
  ],
  youParticipantId: 'p-human',
  publicConfig: const {
    'roundMs': 150000,
    'lockoutMs': [3000, 6000, 9000],
    'targetScore': 2,
  },
  segments: [
    BattleSegment(
      segmentNo: 1,
      gameType: GameType.thread,
      roundCount: 3,
      results: segmentResults,
    ),
  ],
  currentSegmentNo: 1,
  roundsStartedInSegment: 1,
  phase: BattlePhase.inProgress,
  currentRound: currentRound,
  finishedRounds: finishedRounds,
  scores: const {'p-human': 0, 'p-bot': 0},
  lastSeq: 8,
);

Future<void> pumpThreadScreen(
  WidgetTester tester,
  BattleSessionHarness harness,
  BattleState battle, {
  Locale locale = const Locale('ar'),
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final container = await harness.createContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildNightMatchTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: ThreadScreen(battle: battle),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
