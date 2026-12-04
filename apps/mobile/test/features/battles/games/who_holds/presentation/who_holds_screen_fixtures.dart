import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../support/fake_battle_socket_connection.dart';
import 'who_holds_sample_cards.dart';

export 'who_holds_sample_cards.dart';

BattleState buildWhoHoldsRoom({
  required bool isArabic,
  BattleCompleted? completion,
}) {
  BattlePlayer p(String id, int seat, String ar, String en) => BattlePlayer(
    participantId: id,
    kind: BattlePlayerKind.human,
    seat: seat,
    displayName: isArabic ? ar : en,
  );
  return BattleState(
    battleId: 'b-wh-1',
    gameType: GameType.whoHolds,
    isRoomBattle: true,
    players: [
      p('me', 1, 'أحمد سالم', 'Ahmed Salem'),
      p('karim', 2, 'كريم', 'Karim'),
      p('mariam', 3, 'مريم', 'Mariam'),
      p('youssef', 4, 'يوسف', 'Youssef'),
    ],
    youParticipantId: 'me',
    publicConfig: const {'flipMs': 5000, 'starAt': 15, 'wrongLockMs': 4000},
    phase: completion == null ? BattlePhase.inProgress : BattlePhase.completed,
    roundsStartedInSegment: 1,
    completion: completion,
    lastSeq: 12,
  );
}

WhoHoldsRound samplePlayRound({
  required bool isArabic,
  Map<String, WhoHoldsCard>? cards,
  WhoHoldsMyCard? myCard,
  WhoHoldsPendingConditions? pendingConditions,
  DateTime? lockedUntil,
  WhoHoldsNotice? lastNotice,
  WhoHoldsStarMoment? starMoment,
  Map<String, WhoHoldsCaughtCard> recentCaught = const {},
  WhoHoldsSeatState mySeatState = WhoHoldsSeatState.onTable,
  String? hostId = 'me',
}) => WhoHoldsRound(
  roundNo: 1,
  phase: WhoHoldsPhase.playing,
  hostParticipantId: hostId,
  pickDeadlineAt: whoHoldsNow,
  repickDeadlineAt: pendingConditions?.isRepick == true
      ? whoHoldsNow.add(const Duration(seconds: 18))
      : null,
  nextFlipAt: whoHoldsNow.add(const Duration(seconds: 3)),
  lockedUntil: lockedUntil,
  seatOrder: const ['me', 'karim', 'mariam', 'youssef'],
  seats: {
    'me': WhoHoldsSeat(
      participantId: 'me',
      state: mySeatState,
      stars: 1,
      count: 6,
    ),
    'karim': const WhoHoldsSeat(
      participantId: 'karim',
      state: WhoHoldsSeatState.onTable,
      count: 9,
    ),
    'mariam': const WhoHoldsSeat(
      participantId: 'mariam',
      state: WhoHoldsSeatState.onTable,
      count: 3,
    ),
    'youssef': const WhoHoldsSeat(
      participantId: 'youssef',
      state: WhoHoldsSeatState.onTable,
      stars: 1,
      count: 12,
    ),
  },
  cards: cards ?? sampleRivalCards(isArabic: isArabic),
  myCard: myCard,
  pendingConditions: pendingConditions,
  lastNotice: lastNotice,
  starMoment: starMoment,
  recentCaught: recentCaught,
);

Future<void> pumpWhoHoldsScreen(
  WidgetTester tester,
  Widget screen, {
  required Locale locale,
  bool disableAnimations = false,
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        battleSocketConnectionProvider.overrideWithValue(
          FakeBattleSocketConnection(),
        ),
        deviceClockProvider.overrideWithValue(() => whoHoldsNow),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          devicePixelRatio: 2,
          disableAnimations: disableAnimations,
        ),
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
