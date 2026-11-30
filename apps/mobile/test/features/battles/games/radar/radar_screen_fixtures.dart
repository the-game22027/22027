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
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_card.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_tile.dart';
import 'package:the_game/features/battles/games/radar/presentation/views/radar_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_session_harness.dart';

/// The artboards' sample players, in the viewer's language.
RadarCard radarSampleCard(
  String id,
  bool isAr, {
  required (String, String) name,
  required (String, String) nation,
  required (String, String) line,
  required int born,
  required int ucl,
  required (String, String) worldCup,
  int ballonDor = 0,
}) {
  String pick((String, String) text) => isAr ? text.$1 : text.$2;
  return RadarCard(
    entity: EntityRef(entityId: id, name: pick(name)),
    facts: [
      RadarFact(axis: RadarAxis.nation, value: RadarValue.label(pick(nation))),
      RadarFact(axis: RadarAxis.position, value: RadarValue.label(pick(line))),
      RadarFact(axis: RadarAxis.born, value: RadarValue.number(born)),
      RadarFact(axis: RadarAxis.ucl, value: RadarValue.number(ucl)),
      RadarFact(
        axis: RadarAxis.worldCup,
        value: RadarValue.label(pick(worldCup)),
      ),
      RadarFact(axis: RadarAxis.ballonDor, value: RadarValue.number(ballonDor)),
    ],
  );
}

List<RadarCard> radarSampleDeal(bool isAr) => [
  radarSampleCard(
    'e-cafu',
    isAr,
    name: ('كافو', 'Cafu'),
    nation: ('البرازيل', 'Brazil'),
    line: ('مدافع', 'Defender'),
    born: 1970,
    ucl: 1,
    worldCup: ('بطل', 'Champion'),
  ),
  radarSampleCard(
    'e-neuer',
    isAr,
    name: ('نوير', 'Neuer'),
    nation: ('ألمانيا', 'Germany'),
    line: ('حارس', 'Goalkeeper'),
    born: 1986,
    ucl: 2,
    worldCup: ('بطل', 'Champion'),
  ),
  radarSampleCard(
    'e-messi',
    isAr,
    name: ('ميسي', 'Messi'),
    nation: ('الأرجنتين', 'Argentina'),
    line: ('مهاجم', 'Forward'),
    born: 1987,
    ucl: 4,
    worldCup: ('بطل', 'Champion'),
    ballonDor: 8,
  ),
];

/// One of your readings: [spec] is `H`it, `N`ear or `M`iss then the value, with an optional arrow.
RadarGuess radarSampleGuess(
  String participantId,
  int guessNo,
  String? name,
  List<(String, Object, RadarArrow?)> spec,
) => RadarGuess(
  participantId: participantId,
  guessNo: guessNo,
  entity: name == null ? null : EntityRef(entityId: 'e-$guessNo', name: name),
  tiles: [
    for (final (index, (state, value, arrow)) in spec.indexed)
      RadarTile(
        axis: defaultRadarAxes[index],
        state: switch (state) {
          'H' => RadarTileState.hit,
          'N' => RadarTileState.near,
          _ => RadarTileState.miss,
        },
        arrow: arrow,
        value: name == null
            ? null
            : value is int
            ? RadarValue.number(value)
            : RadarValue.label('$value'),
      ),
  ],
);

BattleState buildRadarBattleState({
  required bool isArabic,
  CurrentRound? currentRound,
  List<RoundEnded> finishedRounds = const [],
  int meScore = 0,
  int rivalScore = 0,
}) => BattleState(
  battleId: 'b-radar',
  gameType: GameType.radar,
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
  publicConfig: const {'hideMs': 10000, 'huntMs': 75000},
  segments: const [
    BattleSegment(segmentNo: 1, gameType: GameType.radar, roundCount: 3),
  ],
  currentSegmentNo: 1,
  roundsStartedInSegment: 1,
  phase: BattlePhase.inProgress,
  currentRound: currentRound,
  finishedRounds: finishedRounds,
  scores: {'p-human': meScore, 'p-bot': rivalScore},
  lastSeq: 8,
);

Future<void> pumpRadarScreen(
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
        home: RadarScreen(battle: battle),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
