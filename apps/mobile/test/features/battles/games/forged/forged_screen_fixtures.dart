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
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/presentation/views/forged_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_session_harness.dart';

EntityRef forgedName(String id, bool isAr, (String, String) name) =>
    EntityRef(entityId: id, name: isAr ? name.$1 : name.$2);

ForgedLineup _lineup(
  String prefix,
  bool isAr,
  List<(String, String)> starters,
  int captain,
  List<(String, String)> bench,
) => ForgedLineup(
  starters: [
    for (final (index, name) in starters.indexed)
      ForgedStarter(
        slotId: '$prefix$index',
        player: forgedName('$prefix-$index', isAr, name),
        line: index == 0
            ? 'GK'
            : index < 5
            ? 'DEF'
            : index < 8
            ? 'MID'
            : 'FWD',
        shirtNumber: index + 1,
        isCaptain: index == captain,
      ),
  ],
  bench: [
    for (final (index, name) in bench.indexed)
      forgedName('$prefix-bench-$index', isAr, name),
  ],
);

/// The artboard's 2014 final: Real Madrid 4-1 Atlético after extra time.
ForgedCard forgedSampleCard(bool isAr) {
  final home = _lineup(
    'H',
    isAr,
    const [
      ('كاسياس', 'Casillas'),
      ('كارفاخال', 'Carvajal'),
      ('فاران', 'Varane'),
      ('راموس', 'Ramos'),
      ('كوينتراو', 'Coentrão'),
      ('خضيرة', 'Khedira'),
      ('مودريتش', 'Modrić'),
      ('دي ماريا', 'Di María'),
      ('بيل', 'Bale'),
      ('بنزيما', 'Benzema'),
      ('رونالدو', 'Ronaldo'),
    ],
    0,
    const [('مارسيلو', 'Marcelo'), ('إيسكو', 'Isco'), ('موراتا', 'Morata')],
  );
  final away = _lineup(
    'A',
    isAr,
    const [
      ('كورتوا', 'Courtois'),
      ('خوانفران', 'Juanfran'),
      ('ميراندا', 'Miranda'),
      ('جودين', 'Godín'),
      ('فيليبي لويس', 'Filipe Luís'),
      ('تياجو', 'Tiago'),
      ('جابي', 'Gabi'),
      ('كوكي', 'Koke'),
      ('راؤول جارسيا', 'Raúl García'),
      ('فيا', 'Villa'),
      ('دييجو كوستا', 'Diego Costa'),
    ],
    6,
    const [('أدريان', 'Adrián'), ('سوسا', 'Sosa')],
  );
  EntityRef starter(ForgedLineup side, int index) =>
      side.starters[index].player;
  ForgedGoal goal(
    int index,
    int minute,
    ForgedTeam team,
    EntityRef scorer, [
    EntityRef? assist,
    bool isPenalty = false,
  ]) => ForgedGoal(
    index: index,
    minute: minute,
    team: team,
    scorer: scorer,
    assist: assist,
    isPenalty: isPenalty,
    isOwnGoal: false,
  );
  return ForgedCard(
    title: isAr
        ? 'نهائي دوري أبطال أوروبا 2013-14'
        : 'Champions League final 2013-14',
    home: forgedName('rma', isAr, const ('ريال مدريد', 'Real Madrid')),
    away: forgedName('atm', isAr, const ('أتلتيكو مدريد', 'Atlético Madrid')),
    homeGoals: 4,
    awayGoals: 1,
    isExtraTime: true,
    goals: [
      goal(0, 36, ForgedTeam.away, starter(away, 3)),
      goal(1, 90, ForgedTeam.home, starter(home, 3), starter(home, 6)),
      goal(2, 110, ForgedTeam.home, starter(home, 8), starter(home, 7)),
      goal(3, 118, ForgedTeam.home, home.bench[0]),
      goal(4, 120, ForgedTeam.home, starter(home, 10), null, true),
    ],
    homeLineup: home,
    awayLineup: away,
  );
}

/// The slots the server lets you forge on [forgedSampleCard]: all but the captains' own slots.
const forgedSampleForgeableSlotIds = [
  'G0S', 'G1S', 'G1A', 'G2S', 'G2A', 'G3S', 'G4S', //
  'H1', 'H2', 'H3', 'H4', 'H5', 'H6', 'H7', 'H8', 'H9', 'H10', //
  'A0', 'A1', 'A2', 'A3', 'A4', 'A5', 'A7', 'A8', 'A9', 'A10', 'HC', 'AC',
];

BattleState buildForgedBattleState({
  required bool isArabic,
  CurrentRound? currentRound,
  List<RoundEnded> finishedRounds = const [],
  int meScore = 0,
  int rivalScore = 0,
}) => BattleState(
  battleId: 'b-forged',
  gameType: GameType.forged,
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
  publicConfig: const {'forgeMs': 25000, 'investigateMs': 35000},
  segments: const [
    BattleSegment(segmentNo: 1, gameType: GameType.forged, roundCount: 3),
  ],
  currentSegmentNo: 1,
  roundsStartedInSegment: 1,
  phase: BattlePhase.inProgress,
  currentRound: currentRound,
  finishedRounds: finishedRounds,
  scores: {'p-human': meScore, 'p-bot': rivalScore},
  lastSeq: 8,
);

Future<void> pumpForgedScreen(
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
        home: ForgedScreen(battle: battle),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
