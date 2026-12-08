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

const _lines = ['GK', 'DEF', 'MID', 'FWD'];

ForgedLineup _lineup(
  String prefix,
  bool isAr,
  List<(String, String, int)> starters,
  int captain,
  List<(String, String, String)> bench,
) => ForgedLineup(
  starters: [
    for (final (index, entry) in starters.indexed)
      ForgedStarter(
        slotId: '$prefix$index',
        player: forgedName('$prefix-$index', isAr, (entry.$1, entry.$2)),
        line: _lines[index],
        shirtNumber: entry.$3,
        isCaptain: index == captain,
      ),
  ],
  bench: [
    for (final (index, entry) in bench.indexed)
      forgedName('$prefix-bench-$index', isAr, (entry.$1, entry.$2)),
  ],
  benchLines: [for (final entry in bench) entry.$3],
  benchRoles: [
    for (final entry in bench)
      const {'DEF': 'LB', 'MID': 'CM', 'FWD': 'CF'}[entry.$3],
  ],
);

/// The artboard's 2014 final: Real Madrid 4-1 Atlético after extra time (1 starter per line).
ForgedCard forgedSampleCard(bool isAr) {
  final home = _lineup(
    'H',
    isAr,
    const [
      ('كاسياس', 'Casillas', 1),
      ('راموس', 'Ramos', 4),
      ('مودريتش', 'Modrić', 19),
      ('رونالدو', 'Ronaldo', 7),
    ],
    0,
    const [
      ('مارسيلو', 'Marcelo', 'DEF'),
      ('إيسكو', 'Isco', 'MID'),
      ('موراتا', 'Morata', 'FWD'),
    ],
  );
  final away = _lineup(
    'A',
    isAr,
    const [
      ('كورتوا', 'Courtois', 13),
      ('جودين', 'Godín', 2),
      ('جابي', 'Gabi', 14),
      ('دييجو كوستا', 'Diego Costa', 19),
    ],
    2,
    const [('أدريان', 'Adrián', 'FWD'), ('سوسا', 'Sosa', 'MID')],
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
  final bale = forgedName('H-other-0', isAr, const ('بيل', 'Bale'));
  final diMaria = forgedName('H-other-1', isAr, const ('دي ماريا', 'Di María'));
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
      goal(0, 36, ForgedTeam.away, starter(away, 1)),
      goal(1, 90, ForgedTeam.home, starter(home, 1), starter(home, 2)),
      goal(2, 110, ForgedTeam.home, bale, diMaria),
      goal(3, 118, ForgedTeam.home, home.bench[0]),
      goal(4, 120, ForgedTeam.home, starter(home, 3), null, true),
    ],
    homeLineup: home,
    awayLineup: away,
  );
}

/// The slots the server lets you forge on [forgedSampleCard]: all but the captains' own slots.
const forgedSampleForgeableSlotIds = [
  'SC', 'G0S', 'G1S', 'G1A', 'G2S', 'G2A', 'G3S', 'G4S', //
  'H1', 'H2', 'H3', 'A0', 'A1', 'A3', 'HC', 'AC',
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
