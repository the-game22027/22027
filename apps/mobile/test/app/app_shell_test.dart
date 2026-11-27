import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/app.dart';
import 'package:the_game/core/design/components/match_nav_bar.dart';
import 'package:the_game/features/account/presentation/views/account_screen.dart';
import 'package:the_game/features/battles/arena/presentation/views/play_home_screen.dart';
import 'package:the_game/features/home/presentation/views/home_screen.dart';
import 'package:the_game/features/leaderboards/presentation/views/leaderboard_screen.dart';

import '../helpers/component_golden.dart';
import '../helpers/fake_http_adapter.dart';
import '../helpers/in_memory_token_storage.dart';
import '../helpers/test_overrides.dart';

Future<void> _pumpSignedInApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: await createTestOverrides(
        tokenStorage: InMemoryTokenStorage(testSession),
        httpClientAdapter: FakeHttpAdapter((_) => jsonResponse(meJson)),
      ),
      child: const TheGameApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'a signed-in player lands on the matches tab under the bottom bar',
    (tester) async {
      await _pumpSignedInApp(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(MatchNavBar), findsOneWidget);
    },
  );

  testWidgets('each tab shows its root, and the matches tab keeps its place', (
    tester,
  ) async {
    await _pumpSignedInApp(tester);
    await tester.tap(find.text('Ranking'));
    await tester.pumpAndSettle();
    expect(find.byType(LeaderboardScreen), findsOneWidget);

    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    expect(find.byType(AccountScreen), findsOneWidget);

    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets(
    'the center button opens the arena over the tabs, without the bar',
    (tester) async {
      await _pumpSignedInApp(tester);
      await tester.tap(find.bySemanticsLabel('Play'));
      await tester.pumpAndSettle();
      expect(find.byType(PlayHomeScreen), findsOneWidget);
      expect(find.byType(MatchNavBar), findsNothing);
    },
  );

  testWidgets('the bottom bar matches the Nav artboard', (tester) async {
    await pumpComponentsOnPhone(tester, [
      const SizedBox(height: 600),
      MatchNavBar(
        currentTab: AppTab.squad,
        onTabSelected: (_) {},
        onPlayPressed: () {},
      ),
    ]);
    await expectLater(
      find.byType(MatchNavBar),
      matchesGoldenFile('goldens/nav_bar_ar.png'),
    );
  });
}
