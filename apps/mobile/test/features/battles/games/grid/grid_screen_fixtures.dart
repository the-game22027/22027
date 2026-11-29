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
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/views/grid_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_session_harness.dart';

List<GridCriterion> gridTestRows(bool isAr) => [
  GridCriterion(
    kind: GridCriterionKind.club,
    entity: EntityRef(
      entityId: 'club-rma',
      name: isAr ? 'ريال مدريد' : 'Real Madrid',
    ),
  ),
  GridCriterion(
    kind: GridCriterionKind.club,
    entity: EntityRef(
      entityId: 'club-bar',
      name: isAr ? 'برشلونة' : 'Barcelona',
    ),
  ),
  GridCriterion(
    kind: GridCriterionKind.club,
    entity: EntityRef(
      entityId: 'club-juv',
      name: isAr ? 'يوفنتوس' : 'Juventus',
    ),
  ),
];

List<GridCriterion> gridTestCols(bool isAr) => [
  GridCriterion(
    kind: GridCriterionKind.nationality,
    entity: EntityRef(entityId: 'nat-br', name: isAr ? 'البرازيل' : 'Brazil'),
  ),
  GridCriterion(
    kind: GridCriterionKind.nationality,
    entity: EntityRef(entityId: 'nat-fr', name: isAr ? 'فرنسا' : 'France'),
  ),
  GridCriterion(
    kind: GridCriterionKind.nationality,
    entity: EntityRef(
      entityId: 'nat-ar',
      name: isAr ? 'الأرجنتين' : 'Argentina',
    ),
  ),
];

final Map<GridCell, String> gridMidwayOwners = {
  const GridCell(row: 0, col: 0): 'p-bot',
  const GridCell(row: 2, col: 0): 'p-bot',
  const GridCell(row: 0, col: 1): 'p-human',
  const GridCell(row: 1, col: 1): 'p-human',
};

Map<GridCell, String> gridClaimedNames(bool isAr) => {
  const GridCell(row: 0, col: 0): isAr ? 'مارسيلو' : 'Marcelo',
  const GridCell(row: 2, col: 0): isAr ? 'دانيلو' : 'Danilo',
  const GridCell(row: 0, col: 1): isAr ? 'بنزيما' : 'Benzema',
  const GridCell(row: 1, col: 1): isAr ? 'جريزمان' : 'Griezmann',
  const GridCell(row: 2, col: 1): isAr ? 'بوجبا' : 'Pogba',
};

BattleState buildGridBattleState({
  required bool isArabic,
  CurrentRound? currentRound,
  List<RoundEnded> finishedRounds = const [],
  int meScore = 1,
  int rivalScore = 0,
}) => BattleState(
  battleId: 'b-grid',
  gameType: GameType.grid,
  isRoomBattle: false,
  youParticipantId: 'p-human',
  phase: BattlePhase.inProgress,
  players: [
    BattlePlayer(
      participantId: 'p-human',
      kind: BattlePlayerKind.human,
      seat: 1,
      displayName: isArabic ? 'سفيان' : 'Sofian',
    ),
    BattlePlayer(
      participantId: 'p-bot',
      kind: BattlePlayerKind.bot,
      seat: 2,
      displayName: isArabic ? 'كريم' : 'Karim',
    ),
  ],
  segments: const [
    BattleSegment(segmentNo: 2, gameType: GameType.grid, roundCount: 1),
  ],
  currentSegmentNo: 2,
  roundsStartedInSegment: 1,
  publicConfig: const {'turnMs': 20000},
  currentRound: currentRound,
  finishedRounds: finishedRounds,
  scores: {'p-human': meScore, 'p-bot': rivalScore},
  lastSeq: 10,
);

Future<ProviderContainer> pumpGridScreen(
  WidgetTester tester,
  BattleSessionHarness harness,
  BattleState battle, {
  Locale locale = const Locale('ar'),
  Map<GridCell, String> claimedNames = const {},
  GridRound? lastBoardSnapshot,
  ValueChanged<String>? onReportQuestion,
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
        home: GridScreen(
          battle: battle,
          initialClaimedNames: claimedNames,
          lastBoardSnapshot: lastBoardSnapshot,
          onReportQuestion: onReportQuestion,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return container;
}
