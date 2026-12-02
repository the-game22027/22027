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
import 'package:the_game/features/battles/games/auction/domain/events/auction_events.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'package:the_game/features/battles/games/auction/presentation/views/auction_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_session_harness.dart';
import 'auction_sample_round.dart';

DateTime at(int second) => DateTime.utc(2026, 11, 12, 10, 0, second);

AuctionRound buildAuctionRound(
  bool isAr, {
  AuctionPhase phase = AuctionPhase.picking,
  String picker = 'p-human',
  int? pickedList,
  List<AuctionBid> bids = const [],
  String? turn,
  int deadlineSecond = 9,
  String? prover,
  int? amount,
  bool isAllIn = false,
  int? maxWrong,
  int foundCount = 0,
  int strikes = 0,
  List<AuctionAnswered> feed = const [],
  String? stealer,
}) {
  final names = auctionSampleNames(isAr);
  return AuctionRound(
    roundNo: 1,
    lists: auctionSampleLists(isAr),
    phase: phase,
    pickerParticipantId: picker,
    pickedList: pickedList,
    bids: bids,
    turnParticipantId: turn,
    deadline: at(deadlineSecond),
    proverParticipantId: prover,
    amount: amount,
    isAllIn: isAllIn,
    maxWrong: maxWrong,
    strikes: strikes,
    stealerParticipantId: stealer,
    currentBidderId: bids.lastOrNull?.participantId,
    feed: feed,
    lastAnswer: feed.lastOrNull,
    saidNames: [
      for (final answer in feed)
        if (answer.outcome == AuctionAnswerOutcome.correct)
          AuctionSaidName(
            player: answer.player ?? names.first,
            participantId: answer.participantId,
          ),
    ],
  );
}

RoundEnded buildAuctionEnded(
  bool isAr, {
  required String outcome,
  required int bid,
  required Map<int, String> saidBy,
  List<String> winners = const [],
  int pointsForYou = 0,
}) => RoundEnded(
  serverTime: at(50),
  battleId: 'b-auction',
  seq: 40,
  roundNo: 1,
  questionId: 'q-auction-1',
  winnerParticipantIds: winners,
  reveal: {
    'list': 0,
    'outcome': outcome,
    'bid': bid,
    'answers': [
      for (final (index, name) in auctionSampleNames(isAr).indexed)
        {
          'player': {'entityId': name.entityId, 'name': name.name},
          if (saidBy[index] != null) 'saidBy': saidBy[index],
        },
    ],
  },
  pointsByParticipant: {'p-human': pointsForYou},
  scores: const [],
);

BattleState buildAuctionBattleState({
  required bool isArabic,
  CurrentRound? currentRound,
  List<RoundEnded> finishedRounds = const [],
}) => BattleState(
  battleId: 'b-auction',
  gameType: GameType.auction,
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
    'targetScore': 3,
    'pickMs': 10000,
    'bidding': {'turnMs': 8000, 'minOpeningBid': 1},
    'proof': {'ms': 45000, 'maxWrong': 3},
    'steal': {'ms': 10000, 'names': 1},
    'points': {'roundWin': 1, 'allInWin': 2},
  },
  segments: const [
    BattleSegment(segmentNo: 1, gameType: GameType.auction, roundCount: 7),
  ],
  currentSegmentNo: 1,
  roundsStartedInSegment: 1,
  phase: BattlePhase.inProgress,
  currentRound: currentRound,
  finishedRounds: finishedRounds,
  scores: const {'p-human': 1, 'p-bot': 1},
  lastSeq: 8,
);

/// Pumps [AuctionScreen] and returns how to move it to the next state, as the server would.
Future<Future<void> Function(BattleState)> pumpAuctionScreen(
  WidgetTester tester,
  BattleSessionHarness harness, {
  Locale locale = const Locale('ar'),
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final container = await harness.createContainer();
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
          home: AuctionScreen(battle: battle, onReportQuestion: (_) {}),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  };
}
