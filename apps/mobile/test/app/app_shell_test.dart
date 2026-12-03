import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/app.dart';
import 'package:the_game/core/design/components/app_top_bar.dart';
import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/components/match_nav_bar.dart';
import 'package:the_game/core/design/components/side_menu_frame.dart';
import 'package:the_game/features/battles/arena/presentation/views/play_home_screen.dart';
import 'package:the_game/features/home/presentation/views/home_screen.dart';
import 'package:the_game/features/leaderboards/presentation/views/leaderboard_screen.dart';
import 'package:the_game/features/social/presentation/views/network_screen.dart';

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

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.byType(NetworkScreen), findsOneWidget);

    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the avatar in the top bar opens the side menu', (tester) async {
    await _pumpSignedInApp(tester);
    expect(find.byType(SideMenuFrame), findsNothing);

    await tester.tap(find.bySemanticsLabel('Menu and your account'));
    await tester.pumpAndSettle();

    expect(find.byType(SideMenuFrame), findsOneWidget);
    expect(find.text('My account'), findsOneWidget);
  });

  testWidgets('a swipe from the end edge opens the side menu', (tester) async {
    await _pumpSignedInApp(tester);
    expect(find.byType(SideMenuFrame), findsNothing);

    // English reads left to right, so the end edge is the right one; 40 px in is past the 20 px
    // default strip, inside the 56 px the shell gives the swipe.
    final width = tester.getSize(find.byType(Scaffold).first).width;
    await tester.dragFrom(Offset(width - 40, 300), const Offset(-260, 0));
    await tester.pumpAndSettle();

    expect(find.byType(SideMenuFrame), findsOneWidget);
  });

  group('a swipe over the tabs opens the side menu', () {
    // English reads left to right: the menu is on the right, so opening moves leftwards.
    Future<void> swipeFromTheMiddle(WidgetTester tester, Offset by) async {
      await _pumpSignedInApp(tester);
      final size = tester.getSize(find.byType(Scaffold).first);
      await tester.dragFrom(Offset(size.width / 2, size.height / 2), by);
      await tester.pumpAndSettle();
    }

    testWidgets('from the middle of the screen, toward the menu', (
      tester,
    ) async {
      await swipeFromTheMiddle(tester, const Offset(-200, 0));
      expect(find.byType(SideMenuFrame), findsOneWidget);
    });

    testWidgets('not a short, slow drag', (tester) async {
      await swipeFromTheMiddle(tester, const Offset(-30, 0));
      expect(find.byType(SideMenuFrame), findsNothing);
    });

    testWidgets('not away from the menu', (tester) async {
      await swipeFromTheMiddle(tester, const Offset(200, 0));
      expect(find.byType(SideMenuFrame), findsNothing);
    });

    testWidgets('not a vertical scroll', (tester) async {
      await swipeFromTheMiddle(tester, const Offset(0, -200));
      expect(find.byType(SideMenuFrame), findsNothing);
    });
  });

  testWidgets('the tabs start under the top bar, not under the lamps', (
    tester,
  ) async {
    await _pumpSignedInApp(tester);
    expect(find.byType(AppTopBar), findsOneWidget);
    expect(
      tester.getRect(find.byType(AppTopBar)).height,
      greaterThanOrEqualTo(AppTopBar.barHeight),
    );
  });

  testWidgets(
    'a tab ends exactly where the nav bar starts, the bar counted once',
    (tester) async {
      await _pumpSignedInApp(tester);
      final tabBottomPadding = MediaQuery.paddingOf(
        tester.element(find.byType(HomeScreen)),
      ).bottom;
      final navBar = tester.getRect(
        find.descendant(
          of: find.byType(MatchNavBar),
          matching: find.byType(GlassEdge),
        ),
      );
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      // The tab's bottom padding is the distance from the bar's top to the screen's bottom.
      expect(tabBottomPadding, closeTo(screenHeight - navBar.top, 0.5));
    },
  );

  testWidgets(
    'the center button opens the arena over the tabs, without the bar',
    (tester) async {
      // The arena's world loops for ever; with motion off it stands still and the test can settle.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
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

  testWidgets('the top bar matches the TopBar artboard', (tester) async {
    await pumpComponentsOnPhone(tester, [
      AppTopBar(
        initials: 'م ع',
        hasNews: true,
        onAvatarPressed: () {},
        onNotificationsPressed: () {},
      ),
    ]);
    await expectLater(
      find.byType(AppTopBar),
      matchesGoldenFile('goldens/top_bar_ar.png'),
    );
  });
}
