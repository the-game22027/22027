import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/actions/who_holds_actions.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/views/meen_intro_view.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/views/meen_pick_view.dart';

import 'who_holds_screen_fixtures.dart';

WhoHoldsRound _pickRound({
  required bool isArabic,
  required WhoHoldsSeatState myState,
  WhoHoldsMyCard? myCard,
}) => WhoHoldsRound(
  roundNo: 1,
  phase: WhoHoldsPhase.picking,
  hostParticipantId: 'me',
  pickDeadlineAt: whoHoldsNow.add(const Duration(seconds: 48)),
  chooseDeadlineAt: myState == WhoHoldsSeatState.choosing
      ? whoHoldsNow.add(const Duration(seconds: 6))
      : null,
  seatOrder: const ['me', 'karim', 'mariam', 'youssef'],
  seats: {
    'me': WhoHoldsSeat(participantId: 'me', state: myState),
    'karim': const WhoHoldsSeat(
      participantId: 'karim',
      state: WhoHoldsSeatState.ready,
    ),
    'mariam': const WhoHoldsSeat(
      participantId: 'mariam',
      state: WhoHoldsSeatState.picking,
    ),
    'youssef': const WhoHoldsSeat(
      participantId: 'youssef',
      state: WhoHoldsSeatState.ready,
    ),
  },
  pendingConditions: WhoHoldsPendingConditions(
    conditions: sampleConditions(isArabic: isArabic),
    broader: 0,
    deadlineAt: whoHoldsNow.add(const Duration(seconds: 48)),
  ),
  myCard: myCard,
);

void main() {
  for (final code in ['ar', 'en']) {
    final locale = Locale(code);
    final isAr = code == 'ar';
    String golden(String name) => 'goldens/meen_${name}_$code.png';

    testWidgets('MeenIntro golden ($code)', (tester) async {
      await pumpWhoHoldsScreen(
        tester,
        MeenIntroView(
          battle: buildWhoHoldsRoom(isArabic: isAr),
          roomCode: 'K7M2QX',
          onStartPick: () {},
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenIntroView),
        matchesGoldenFile(golden('intro')),
      );
    });

    testWidgets('MeenPick write golden ($code)', (tester) async {
      await pumpWhoHoldsScreen(
        tester,
        MeenPickView(
          battle: buildWhoHoldsRoom(isArabic: isAr),
          round: _pickRound(isArabic: isAr, myState: WhoHoldsSeatState.picking),
          roomCode: 'K7M2QX',
          onPick: (_) {},
          onShowCondition: (_) {},
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenPickView),
        matchesGoldenFile(golden('pick_write')),
      );
    });

    testWidgets('MeenPick rejected golden ($code)', (tester) async {
      await pumpWhoHoldsScreen(
        tester,
        MeenPickView(
          battle: buildWhoHoldsRoom(isArabic: isAr),
          round: _pickRound(isArabic: isAr, myState: WhoHoldsSeatState.picking),
          roomCode: 'K7M2QX',
          refusal: WhoHoldsPickResult(
            accepted: false,
            refusalCode: 'PLAYER_MISSES_CONDITION',
            missingConditions: const [1],
            typedText: isAr ? 'بوفون' : 'Buffon',
          ),
          onPick: (_) {},
          onShowCondition: (_) {},
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenPickView),
        matchesGoldenFile(golden('pick_rejected')),
      );
    });

    testWidgets('MeenPick choose golden ($code)', (tester) async {
      await pumpWhoHoldsScreen(
        tester,
        MeenPickView(
          battle: buildWhoHoldsRoom(isArabic: isAr),
          round: _pickRound(
            isArabic: isAr,
            myState: WhoHoldsSeatState.choosing,
            myCard: sampleMyCard(isArabic: isAr, isPlaced: false),
          ),
          roomCode: 'K7M2QX',
          onPick: (_) {},
          onShowCondition: (_) {},
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenPickView),
        matchesGoldenFile(golden('pick_choose')),
      );
    });

    testWidgets('MeenPick ready golden ($code)', (tester) async {
      await pumpWhoHoldsScreen(
        tester,
        MeenPickView(
          battle: buildWhoHoldsRoom(isArabic: isAr),
          round: _pickRound(
            isArabic: isAr,
            myState: WhoHoldsSeatState.ready,
            myCard: sampleMyCard(isArabic: isAr, open: const {}),
          ),
          roomCode: 'K7M2QX',
          onPick: (_) {},
          onShowCondition: (_) {},
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenPickView),
        matchesGoldenFile(golden('pick_ready')),
      );
    });
  }
}
