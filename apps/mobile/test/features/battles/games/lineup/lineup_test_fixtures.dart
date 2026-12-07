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
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/features/battles/games/lineup/presentation/views/lineup_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_session_harness.dart';
import 'lineup_point_value_fixtures.dart';
import 'lineup_teams_fixture.dart';

const lineupSpecs = [
  LineupSlotSpec(slot: 0, line: 'GK', role: 'GK', isCaptain: false),
  LineupSlotSpec(slot: 1, line: 'DEF', role: 'LB', isCaptain: false),
  LineupSlotSpec(slot: 2, line: 'DEF', role: 'CB', isCaptain: false),
  LineupSlotSpec(slot: 3, line: 'DEF', role: 'CB', isCaptain: false),
  LineupSlotSpec(slot: 4, line: 'DEF', role: 'RB', isCaptain: false),
  LineupSlotSpec(slot: 5, line: 'MID', role: 'CM', isCaptain: false),
  LineupSlotSpec(slot: 6, line: 'MID', role: 'DM', isCaptain: false),
  LineupSlotSpec(slot: 7, line: 'MID', role: 'CM', isCaptain: true),
  LineupSlotSpec(slot: 8, line: 'FWD', role: 'LW', isCaptain: false),
  LineupSlotSpec(slot: 9, line: 'FWD', role: 'CF', isCaptain: false),
  LineupSlotSpec(slot: 10, line: 'FWD', role: 'RW', isCaptain: false),
];

List<EntityRef> lineupShown(bool isArabic) => isArabic
    ? const [
        EntityRef(entityId: 'p6', name: 'فابينيو'),
        EntityRef(entityId: 'fake', name: 'شاكيري'),
        EntityRef(entityId: 'p3', name: 'ماتيب'),
      ]
    : const [
        EntityRef(entityId: 'p6', name: 'Fabinho'),
        EntityRef(entityId: 'fake', name: 'Shaqiri'),
        EntityRef(entityId: 'p3', name: 'Matip'),
      ];

String lineupTitle(bool isArabic) => isArabic
    ? 'ليفربول أمام توتنهام، نهائي دوري الأبطال 2019 (2–0)'
    : 'Liverpool against Tottenham, 2019 Champions League final (2–0)';

BattleState buildLineupBattleState({
  required bool isArabic,
  CurrentRound? currentRound,
  List<RoundEnded> finishedRounds = const [],
  int meScore = 0,
  int rivalScore = 0,
  int segmentRoundCount = 3,
}) => BattleState(
  battleId: 'b-lineup',
  gameType: GameType.lineup,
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
    'roundMs': 60000,
    'lockoutMs': [2000],
  },
  segments: [
    BattleSegment(
      segmentNo: 1,
      gameType: GameType.lineup,
      roundCount: segmentRoundCount,
    ),
  ],
  currentSegmentNo: 1,
  roundsStartedInSegment: 1,
  phase: BattlePhase.inProgress,
  currentRound: currentRound,
  finishedRounds: finishedRounds,
  scores: {'p-human': meScore, 'p-bot': rivalScore},
  lastSeq: 10,
);

LineupRound buildMidwayRound(
  bool isArabic, {
  DateTime? lockedUntil,
  bool unmasked = false,
  Map<int, String> letters = const {},
}) {
  final names = isArabic
      ? {
          0: 'أليسون',
          1: 'روبرتسون',
          2: 'فان دايك',
          3: 'ماتيب',
          6: 'فابينيو',
          7: 'هندرسون',
          8: 'ماني',
          10: 'صلاح',
        }
      : {
          0: 'Alisson',
          1: 'Robertson',
          2: 'Van Dijk',
          3: 'Matip',
          6: 'Fabinho',
          7: 'Henderson',
          8: 'Mane',
          10: 'Salah',
        };
  final owners = <int, String?>{
    0: 'p-human',
    1: 'p-human',
    8: 'p-human',
    2: 'p-bot',
    7: 'p-bot',
    10: 'p-bot',
    if (unmasked) 3: null,
    if (unmasked) 6: null,
  };
  return LineupRound(
    roundNo: 1,
    title: lineupTitle(isArabic),
    teams: lineupTeams(isArabic),
    slots: [
      for (final spec in lineupSpecs)
        owners.containsKey(spec.slot)
            ? LineupSlotView(
                spec: spec,
                placed: EntityRef(
                  entityId: 'p${spec.slot}',
                  name: names[spec.slot]!,
                ),
                placedBy: owners[spec.slot],
              )
            : LineupSlotView(spec: spec),
    ],
    shown: lineupShown(isArabic),
    pointValues: lineupPointValues,
    // Three starters each; the rival's include the captain (2); unmasking the fake adds 3.
    pointsByParticipant: {'p-human': unmasked ? 6 : 3, 'p-bot': 4},
    roundDeadlineAt: DateTime.utc(2026, 11, 12, 10, 0, 38),
    hintsAt: DateTime.utc(2026, 11, 12, 10, 0, 30),
    letters: letters,
    fake: unmasked
        ? EntityRef(entityId: 'fake', name: isArabic ? 'شاكيري' : 'Shaqiri')
        : null,
    fakeUnmaskedBy: unmasked ? 'p-human' : null,
    hasUsedYourAccusation: unmasked,
    yourLockedUntil: lockedUntil,
  );
}

Future<ProviderContainer> pumpLineupScreen(
  WidgetTester tester,
  BattleSessionHarness harness,
  BattleState battle, {
  Locale locale = const Locale('ar'),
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
        home: LineupScreen(battle: battle, onReportQuestion: onReportQuestion),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return container;
}
