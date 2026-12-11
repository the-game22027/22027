import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/arena/presentation/widgets/match_found_view.dart';

import 'match_found_view_harness.dart';

void main() {
  testWidgets(
    'random match shows the ranked chip and a room the friendly one',
    (tester) async {
      final session = await MatchFoundSession.open();
      addTearDown(tester.view.reset);
      await session.pump(
        tester,
        matchFoundPayload('ROOM', matchFoundHumans(), oneSegmentFound),
      );
      final l10n = matchFoundL10n(tester);
      expect(find.text(l10n.battleRoomReadyTitle), findsOneWidget);
      expect(find.text(l10n.battleMatchFoundFriendly), findsOneWidget);
      expect(find.text(l10n.battleMatchFoundRanked), findsNothing);

      await session.pump(
        tester,
        matchFoundPayload('MATCHMAKING', matchFoundHumans(), oneSegmentFound),
      );
      expect(find.text(l10n.battleMatchFoundTitle), findsOneWidget);
      expect(find.text(l10n.battleMatchFoundRanked), findsOneWidget);
      expect(find.text(l10n.battleMatchFoundFriendly), findsNothing);
    },
  );

  testWidgets('two segments list both games, first up, and the round total', (
    tester,
  ) async {
    final session = await MatchFoundSession.open();
    addTearDown(tester.view.reset);
    await session.pump(
      tester,
      matchFoundPayload('MATCHMAKING', matchFoundHumans(), const [
        {'segmentNo': 1, 'gameType': 'BUZZER', 'roundCount': 3},
        {'segmentNo': 2, 'gameType': 'GRID', 'roundCount': 2},
      ]),
    );
    final l10n = matchFoundL10n(tester);
    expect(find.text(l10n.playBuzzerName), findsOneWidget);
    expect(find.text(l10n.playGridName), findsOneWidget);
    expect(find.text(l10n.battleMatchFoundFirstUp), findsOneWidget);
    expect(find.text(l10n.battleMatchFoundTotalRounds(5)), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(MatchFoundView),
        matching: find.byType(Spacer),
      ),
      findsNothing,
    );
  });

  testWidgets('tapping ready marks me ready once, under my card', (
    tester,
  ) async {
    final session = await MatchFoundSession.open();
    addTearDown(tester.view.reset);
    await session.pump(
      tester,
      matchFoundPayload('MATCHMAKING', matchFoundBotMatch(), oneSegmentFound),
      disableAnimations: true,
    );
    await tester.tap(find.byKey(const Key('battle-ready')));
    await tester.pump();
    final l10n = matchFoundL10n(tester);
    expect(find.text(l10n.battleMatchFoundYouReady), findsOneWidget);
    expect(find.text(l10n.battleReadyWaiting), findsOneWidget);
    expect(
      session.harness.socket.sentEventNames.where(
        (name) => name == 'battle:ready',
      ),
      hasLength(1),
    );
  });

  testWidgets('nothing overflows at 320×640 with text scale 1.3', (
    tester,
  ) async {
    final session = await MatchFoundSession.open();
    addTearDown(tester.view.reset);
    for (final language in ['ar', 'en']) {
      final arabic = language == 'ar';
      await session.pump(
        tester,
        matchFoundPayload(
          'MATCHMAKING',
          matchFoundBotMatch(
            me: arabic ? 'عبد الرحمن محمد صلاح' : 'Christopher Alexander',
            rival: arabic
                ? 'المنافس الآلي الطويل جدا'
                : 'Automated Rival Player',
          ),
          threeSegmentsFound,
        ),
        locale: Locale(language),
        size: const Size(320, 640),
        textScale: 1.3,
        disableAnimations: true,
      );
      expect(tester.takeException(), isNull);
    }
  });

  for (final language in ['ar', 'en']) {
    testWidgets('golden random vs bot and room vs human ($language)', (
      tester,
    ) async {
      final session = await MatchFoundSession.open();
      addTearDown(tester.view.reset);
      final arabic = language == 'ar';
      final locale = Locale(language);
      await session.pump(
        tester,
        matchFoundPayload(
          'MATCHMAKING',
          matchFoundBotMatch(
            me: arabic ? 'أحمد' : 'Adam',
            rival: arabic ? 'بوت كريم' : 'Bot Karim',
          ),
          threeSegmentsFound,
        ),
        locale: locale,
        disableAnimations: true,
        devicePixelRatio: 2,
      );
      await expectLater(
        find.byType(MatchFoundView),
        matchesGoldenFile('goldens/match_found_random_$language.png'),
      );
      await session.pump(
        tester,
        matchFoundPayload(
          'ROOM',
          matchFoundHumans(
            me: arabic ? 'أحمد' : 'Adam',
            rival: arabic ? 'كريم' : 'Karim',
          ),
          oneSegmentFound,
        ),
        locale: locale,
        disableAnimations: true,
        devicePixelRatio: 2,
      );
      await expectLater(
        find.byType(MatchFoundView),
        matchesGoldenFile('goldens/match_found_room_$language.png'),
      );
    });
  }
}
