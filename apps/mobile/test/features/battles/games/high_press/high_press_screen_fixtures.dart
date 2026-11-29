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
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';
import 'package:the_game/features/battles/games/high_press/presentation/views/high_press_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_session_harness.dart';

PressCard pressBaseCard(bool isAr) => PressCard(
  cardId: 'real',
  group: PressCardGroup.club,
  label: isAr ? 'لعب في ريال مدريد' : 'Played for Real Madrid',
);

List<PressCard> pressDealtHand(bool isAr) => [
  PressCard(
    cardId: 'pl',
    group: PressCardGroup.league,
    label: isAr ? 'لعب في الدوري الإنجليزي' : 'Played in the Premier League',
  ),
  PressCard(
    cardId: 'europe',
    group: PressCardGroup.origin,
    label: isAr ? 'أوروبي' : 'European',
  ),
  PressCard(
    cardId: 'def',
    group: PressCardGroup.position,
    label: isAr ? 'مدافع' : 'Defender',
  ),
];

List<StackedPressCard> buildPressStack(bool isAr, int count) {
  final all = [
    StackedPressCard(card: pressBaseCard(isAr)),
    StackedPressCard(
      card: PressCard(
        cardId: 'ucl',
        group: PressCardGroup.honour,
        label: isAr
            ? 'كسب دوري أبطال أوروبا (من 2014)'
            : 'Won UEFA Champions League (since 2014)',
      ),
      addedBy: 'p-human',
    ),
    StackedPressCard(
      card: PressCard(
        cardId: 'after90',
        group: PressCardGroup.era,
        label: isAr ? 'مواليد بعد 1990' : 'Born after 1990',
      ),
      addedBy: 'p-bot',
    ),
    StackedPressCard(
      card: PressCard(
        cardId: 'pl',
        group: PressCardGroup.league,
        label: isAr
            ? 'لعب في الدوري الإنجليزي'
            : 'Played in the Premier League',
      ),
      addedBy: 'p-human',
    ),
    StackedPressCard(
      card: PressCard(
        cardId: 'chelsea',
        group: PressCardGroup.club,
        label: isAr ? 'لعب في تشيلسي' : 'Played for Chelsea',
      ),
      addedBy: 'p-bot',
    ),
  ];
  return all.take(count).toList();
}

BattleState buildHighPressBattleState({
  required bool isArabic,
  CurrentRound? currentRound,
  List<RoundEnded> finishedRounds = const [],
  int meScore = 6,
  int rivalScore = 0,
}) => BattleState(
  battleId: 'b-press',
  gameType: GameType.highPress,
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
  publicConfig: const {'turnMs': 12000, 'proveMs': 15000},
  segments: const [
    BattleSegment(segmentNo: 1, gameType: GameType.highPress, roundCount: 3),
  ],
  currentSegmentNo: 1,
  roundsStartedInSegment: 1,
  phase: BattlePhase.inProgress,
  currentRound: currentRound,
  finishedRounds: finishedRounds,
  scores: {'p-human': meScore, 'p-bot': rivalScore},
  lastSeq: 8,
);

Future<void> pumpHighPressScreen(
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
        home: HighPressScreen(battle: battle),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
