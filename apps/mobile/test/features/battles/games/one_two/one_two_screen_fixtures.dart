import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';
import 'package:the_game/features/battles/games/one_two/presentation/views/one_two_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_session_harness.dart';
import 'one_two_sample_names.dart';

/// Bale (seed) → Godín (the rival, faced him in the 2016 final) → Ramos (you, 2014 final).
List<OneTwoReturn> oneTwoSampleChain(bool isAr, {int length = 2}) => [
  OneTwoReturn(
    entity: oneTwoName('godin', isAr),
    passType: 'FACED_IN_FINAL',
    returnedBy: 'p-bot',
    evidence: oneTwoFinal(2016, isAr),
  ),
  OneTwoReturn(
    entity: oneTwoName('ramos', isAr),
    passType: 'SCORED_IN_SAME_MATCH',
    returnedBy: 'p-human',
    evidence: oneTwoFinal(2014, isAr),
  ),
].take(length).toList();

OneTwoRound buildOneTwoRound(
  bool isAr, {
  int chainLength = 0,
  String passerId = 'p-human',
  OneTwoPhase phase = OneTwoPhase.picking,
  List<String> offer = const [],
  String? passType,
  DateTime? deadline,
  bool isPassRandom = false,
}) {
  final chain = oneTwoSampleChain(isAr, length: chainLength);
  final seed = oneTwoName('bale', isAr);
  return OneTwoRound(
    roundNo: 1,
    seed: seed,
    ball: chain.isEmpty ? seed : chain.last.entity,
    passerId: passerId,
    phase: phase,
    offer: offer,
    passType: passType,
    deadline: deadline ?? DateTime.utc(2026, 11, 12, 10, 0, 4),
    chain: chain,
    burned: [seed, for (final link in chain) link.entity],
    isPassRandom: isPassRandom,
  );
}

Map<String, Object?> _ref(EntityRef ref) => {
  'entityId': ref.entityId,
  'name': ref.name,
};

RoundEnded buildOneTwoEnded(
  bool isAr, {
  required int roundNo,
  required List<OneTwoReturn> chain,
  String seed = 'bale',
  String endReason = 'MISSED',
  Map<String, Object?>? missed,
  List<String> examples = const [],
  List<String> winners = const [],
}) => RoundEnded(
  serverTime: DateTime.utc(2026, 11, 12, 10, 1),
  battleId: 'b-one-two',
  seq: 20 + roundNo,
  roundNo: roundNo,
  questionId: 'q-one-two-$roundNo',
  winnerParticipantIds: winners,
  reveal: {
    'seed': _ref(oneTwoName(seed, isAr)),
    'chain': [
      for (final link in chain)
        {
          'entity': _ref(link.entity),
          'passType': link.passType,
          'returnedBy': link.returnedBy,
          'evidence': link.evidence,
        },
    ],
    'endReason': endReason,
    'missed': missed,
    'examples': [for (final id in examples) _ref(oneTwoName(id, isAr))],
  },
  pointsByParticipant: {for (final id in winners) id: 1},
  scores: const [],
);

BattleState buildOneTwoBattleState({
  required bool isArabic,
  CurrentRound? currentRound,
  List<RoundEnded> finishedRounds = const [],
  List<SegmentResult>? segmentResults,
}) => BattleState(
  battleId: 'b-one-two',
  gameType: GameType.oneTwo,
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
  publicConfig: const {'pickMs': 5000, 'answerMs': 10000, 'targetScore': 3},
  segments: [
    BattleSegment(
      segmentNo: 1,
      gameType: GameType.oneTwo,
      roundCount: 7,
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

Future<void> pumpOneTwoScreen(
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
        home: OneTwoScreen(battle: battle, onReportQuestion: (_) {}),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
