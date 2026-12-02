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
import 'package:the_game/features/battles/games/hex/domain/models/hex_race_outcome.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';
import 'package:the_game/features/battles/games/hex/presentation/views/hex_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'hex_sample_board.dart';

DateTime at(int second) => DateTime.utc(2026, 11, 12, 10, 0, second);

HexRound buildHexRound(
  bool isAr, {
  List<String?>? owners,
  HexPhase phase = HexPhase.picking,
  String turn = 'p-human',
  int deadlineSecond = 4,
  int? racingCell,
  Map<String, DateTime> lockedUntil = const {},
  Map<String, int> clearsLeft = const {'p-human': 1, 'p-bot': 1},
  int picks = 8,
  HexRaceOutcome? lastRace,
}) => HexRound(
  roundNo: 1,
  size: 5,
  board: hexSampleLetters(isAr),
  owners: owners ?? hexMidOwners(),
  sides: const {'p-human': HexSide.westEast, 'p-bot': HexSide.northSouth},
  phase: phase,
  turnParticipantId: turn,
  deadline: at(deadlineSecond),
  clearsLeft: clearsLeft,
  racingCell: racingCell,
  question: racingCell == null && lastRace == null
      ? null
      : hexSampleQuestion(isAr),
  letter: racingCell == null ? null : hexSampleLetters(isAr)[racingCell],
  lockedUntil: lockedUntil,
  picks: picks,
  lastRace: lastRace,
  lastRightNames: lastRace == null ? const [] : hexOtherNames(isAr),
);

RoundEnded buildHexEnded({
  required String outcome,
  required List<String?> owners,
  List<int> path = const [],
  List<String> winners = const [],
}) => RoundEnded(
  serverTime: at(50),
  battleId: 'b-hex',
  seq: 60,
  roundNo: 1,
  questionId: 'q-hex-1',
  winnerParticipantIds: winners,
  reveal: {'outcome': outcome, 'path': path, 'owners': owners},
  pointsByParticipant: {for (final id in winners) id: 1},
  scores: const [],
);

BattleState buildHexBattleState({
  required bool isArabic,
  CurrentRound? currentRound,
  List<RoundEnded> finishedRounds = const [],
}) => BattleState(
  battleId: 'b-hex',
  gameType: GameType.hex,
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
    'pickMs': 5000,
    'answerMs': 15000,
    'lockoutMs': [3000],
    'maxPicks': 60,
    'clear': {'usesPerBattle': 1},
  },
  segments: const [
    BattleSegment(segmentNo: 1, gameType: GameType.hex, roundCount: 1),
  ],
  currentSegmentNo: 1,
  roundsStartedInSegment: 1,
  phase: BattlePhase.inProgress,
  currentRound: currentRound,
  finishedRounds: finishedRounds,
  scores: const {'p-human': 0, 'p-bot': 0},
  lastSeq: 8,
);

/// Pumps [HexScreen] and returns how to move it to the next state, as the server would.
Future<Future<void> Function(BattleState)> pumpHexScreen(
  WidgetTester tester,
  BattleSessionHarness harness, {
  Locale locale = const Locale('ar'),
  bool withSessionRound = false,
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final container = await harness.createContainer();
  addTearDown(container.dispose);
  if (withSessionRound) {
    // Commands need a round in the session; the screen still shows the battle it is given.
    for (final (seq, type, data) in [
      (
        1,
        'battle:found',
        {
          'gameType': 'HEX',
          'mode': 'MATCHMAKING',
          'players': [humanPlayerJson, botPlayerJson],
          'youParticipantId': 'p-human',
          'config': <String, Object?>{},
          'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
        },
      ),
      (
        2,
        'battle:started',
        {
          'startedAt': serverTime,
          'players': [humanPlayerJson, botPlayerJson],
        },
      ),
      (
        3,
        'round:start',
        {
          'roundNo': 1,
          'gameType': 'HEX',
          'size': 5,
          'board': hexSampleLetters(true),
          'sides': {'p-human': 'WEST_EAST', 'p-bot': 'NORTH_SOUTH'},
          'firstPickerParticipantId': 'p-human',
          'pickDeadlineAt': '2026-11-12T10:00:05.000Z',
          'clearsLeft': {'p-human': 1, 'p-bot': 1},
        },
      ),
    ]) {
      harness.socket.receive(type, battleEnvelope(type, seq, data));
      await tester.pump();
    }
  }
  return (BattleState battle) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildNightMatchTheme(),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: HexScreen(battle: battle, onReportQuestion: (_) {}),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  };
}
