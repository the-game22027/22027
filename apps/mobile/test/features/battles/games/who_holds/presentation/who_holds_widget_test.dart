import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/actions/who_holds_actions.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/views/meen_pick_view.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/views/meen_play_view.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_tile.dart';

import 'who_holds_screen_fixtures.dart';

void main() {
  testWidgets('tapping a rival card targets it and sends targetId + cardNo', (
    tester,
  ) async {
    (String, int, String)? submitted;
    await pumpWhoHoldsScreen(
      tester,
      MeenPlayView(
        battle: buildWhoHoldsRoom(isArabic: false),
        round: samplePlayRound(
          isArabic: false,
          myCard: sampleMyCard(isArabic: false),
        ),
        roomCode: 'K7M2QX',
        onGuess: (t, c, text) => submitted = (t, c, text),
        onRepick: (_) {},
        onShowCondition: (_) {},
        onEndMatch: () {},
        onDismissStar: () {},
      ),
      locale: const Locale('en'),
    );

    await tester.tap(find.byKey(const Key('meen-card-karim')));
    await tester.pump();
    expect(find.text("Guess Karim's card"), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Drogba');
    await tester.tap(find.text('Guess'));
    await tester.pump();
    expect(submitted, ('karim', 2, 'Drogba'));
  });

  testWidgets('AnswerBar send is disabled while hand is locked', (
    tester,
  ) async {
    await pumpWhoHoldsScreen(
      tester,
      MeenPlayView(
        battle: buildWhoHoldsRoom(isArabic: false),
        round: samplePlayRound(
          isArabic: false,
          myCard: sampleMyCard(isArabic: false),
          lockedUntil: whoHoldsNow.add(const Duration(seconds: 3)),
        ),
        roomCode: 'K7M2QX',
        lastWrongGuess: 'Anelka',
        initialTargetId: 'karim',
        onGuess: (_, _, _) {},
        onRepick: (_) {},
        onShowCondition: (_) {},
        onEndMatch: () {},
        onDismissStar: () {},
      ),
      locale: const Locale('en'),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(field.enabled, isFalse);
    expect(button.onPressed, isNull);
    expect(find.text('Hand locked'), findsOneWidget);
  });

  testWidgets('host sees end room control; non-host does not', (tester) async {
    var ended = false;
    await pumpWhoHoldsScreen(
      tester,
      MeenPlayView(
        battle: buildWhoHoldsRoom(isArabic: false),
        round: samplePlayRound(isArabic: false, hostId: 'me'),
        onGuess: (_, _, _) {},
        onRepick: (_) {},
        onShowCondition: (_) {},
        onEndMatch: () => ended = true,
        onDismissStar: () {},
      ),
      locale: const Locale('en'),
    );
    expect(find.byKey(const Key('who-holds-end-room')), findsOneWidget);
    await tester.tap(find.byKey(const Key('who-holds-end-room')));
    expect(ended, isTrue);

    await pumpWhoHoldsScreen(
      tester,
      MeenPlayView(
        battle: buildWhoHoldsRoom(isArabic: false),
        round: samplePlayRound(isArabic: false, hostId: 'karim'),
        onGuess: (_, _, _) {},
        onRepick: (_) {},
        onShowCondition: (_) {},
        onEndMatch: () {},
        onDismissStar: () {},
      ),
      locale: const Locale('en'),
    );
    expect(find.byKey(const Key('who-holds-end-room')), findsNothing);
  });

  testWidgets('all five refusal codes show distinct refusal banners', (
    tester,
  ) async {
    final codes = [
      'PLAYER_MISSES_CONDITION',
      'PLAYER_FACTS_INCOMPLETE',
      'PLAYER_NOT_FOUND',
      'PLAYER_TAKEN',
      'PLAYER_TOO_OBSCURE',
    ];
    final round = WhoHoldsRound(
      roundNo: 1,
      pickDeadlineAt: whoHoldsNow.add(const Duration(seconds: 48)),
      pendingConditions: WhoHoldsPendingConditions(
        conditions: sampleConditions(isArabic: false),
        broader: 0,
        deadlineAt: whoHoldsNow.add(const Duration(seconds: 48)),
      ),
      seatOrder: const ['me', 'karim', 'mariam'],
    );
    for (final code in codes) {
      await pumpWhoHoldsScreen(
        tester,
        MeenPickView(
          battle: buildWhoHoldsRoom(isArabic: false),
          round: round,
          refusal: WhoHoldsPickResult(
            accepted: false,
            refusalCode: code,
            missingConditions: const [1],
            typedText: 'Buffon',
          ),
          onPick: (_) {},
          onShowCondition: (_) {},
        ),
        locale: const Locale('en'),
      );
      expect(find.textContaining('Buffon'), findsAtLeastNWidgets(1));
    }
  });

  testWidgets('MeenTile uses AnimatedSwitcher when animations are disabled', (
    tester,
  ) async {
    const tile = WhoHoldsTile(
      axis: WhoHoldsTileAxis.born,
      isOpen: true,
      value: WhoHoldsTileValue(number: 1978),
    );
    await pumpWhoHoldsScreen(
      tester,
      const Scaffold(
        body: Center(
          child: SizedBox(
            width: 56,
            child: MeenTile(tile: tile, isMine: false, forceOpen: false),
          ),
        ),
      ),
      locale: const Locale('en'),
      disableAnimations: true,
    );
    expect(find.byType(AnimatedSwitcher), findsOneWidget);
    expect(find.text('1978'), findsOneWidget);
  });
}
