import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_session_harness.dart';
import 'imposter_sample_table.dart';

DateTime at(int second) => DateTime.utc(2026, 11, 12, 10, 0, second);

ImposterRound buildImposterRound(
  bool isAr, {
  bool isImposter = false,
  ImposterPhase phase = ImposterPhase.clues,
  int clueCount = 0,
  int? turnSecond,
  List<String> voted = const [],
  String? yourVote,
  int? voteSecond,
  String? imposterId,
  Map<String, String?>? votes,
  bool? isCaught,
  int? guessSecond,
}) => ImposterRound(
  roundNo: 1,
  order: imposterSampleOrder,
  clueRounds: 2,
  maxClueLength: 40,
  isImposter: isImposter,
  secret: isImposter ? null : imposterSampleSecret(isAr),
  phase: phase,
  turn: phase == ImposterPhase.clues
      ? ImposterTurnView(
          participantId: imposterSampleOrder[clueCount % 5],
          clueRound: clueCount ~/ 5 + 1,
          clueDeadlineAt: at(turnSecond ?? 14),
        )
      : null,
  clues: imposterSampleClues(isAr, clueCount),
  votedParticipantIds: voted,
  yourVote: yourVote,
  voteDeadlineAt: voteSecond == null ? null : at(voteSecond),
  imposterId: imposterId,
  votes: votes,
  isCaught: isCaught,
  guessDeadlineAt: guessSecond == null ? null : at(guessSecond),
);

RoundEnded buildImposterEnded(
  bool isAr, {
  required int roundNo,
  required String imposterId,
  required Map<String, String?> votes,
  required bool isCaught,
  required Map<String, int> points,
  bool? isGuessRight,
}) => RoundEnded(
  serverTime: at(50),
  battleId: 'b-imposter',
  seq: 40 + roundNo,
  roundNo: roundNo,
  questionId: 'q-imposter-$roundNo',
  winnerParticipantIds: const [],
  reveal: {
    'secret': {'entityId': 'salah', 'name': imposterSampleSecret(isAr).name},
    'imposterId': imposterId,
    'votes': votes,
    'caught': isCaught,
    'guess': isGuessRight == null ? null : {'right': isGuessRight},
    'clues': [
      for (final clue in imposterSampleClues(isAr, 10))
        {
          'participantId': clue.participantId,
          'clueRound': clue.clueRound,
          'text': clue.text,
        },
    ],
  },
  pointsByParticipant: points,
  scores: const [],
);

BattleState buildImposterBattleState({
  required bool isArabic,
  CurrentRound? currentRound,
  List<RoundEnded> finishedRounds = const [],
}) => BattleState(
  battleId: 'b-imposter',
  gameType: GameType.imposter,
  isRoomBattle: true,
  players: imposterSamplePlayers(isArabic),
  youParticipantId: 'p-me',
  publicConfig: const {
    'clueMs': 20000,
    'voteMs': 30000,
    'guessMs': 15000,
    'points': {
      'rightVote': 1,
      'onlyRightVote': 1,
      'perMissedVote': 1,
      'rightGuess': 2,
    },
  },
  segments: const [
    BattleSegment(segmentNo: 1, gameType: GameType.imposter, roundCount: 5),
  ],
  currentSegmentNo: 1,
  roundsStartedInSegment: 1,
  phase: BattlePhase.inProgress,
  currentRound: currentRound,
  finishedRounds: finishedRounds,
  scores: const {
    'p-me': 1,
    'p-karim': 0,
    'p-mariam': 1,
    'p-youssef': 3,
    'p-nour': 1,
  },
  lastSeq: 8,
);

/// Pumps [home] (built from the battle) and returns how to move it to the next state.
Future<Future<void> Function(BattleState)> pumpImposter(
  WidgetTester tester,
  Widget Function(BattleState battle) home, {
  Locale locale = const Locale('ar'),
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final container = await BattleSessionHarness().createContainer();
  addTearDown(container.dispose);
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
          home: home(battle),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  };
}
