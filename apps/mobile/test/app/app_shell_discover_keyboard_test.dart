import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/app.dart';
import 'package:the_game/core/design/components/app_top_bar.dart';
import 'package:the_game/core/design/components/tab_title.dart';
import 'package:the_game/core/design/icons/world_art.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/views/network_screen.dart';
import 'package:the_game/features/social/social_providers.dart';

import '../features/social/support/fake_social_repositories.dart';
import '../helpers/fake_http_adapter.dart';
import '../helpers/in_memory_token_storage.dart';
import '../helpers/test_overrides.dart';

const _me = PublicUser(id: 'me', displayName: 'Me');

List<FriendRequest> _manyOutgoingRequests(int count) => [
  for (var i = 0; i < count; i++)
    FriendRequest(
      id: 'out-$i',
      from: _me,
      to: PublicUser(id: 'u-out-$i', displayName: 'Player $i', username: 'p$i'),
      status: FriendRequestStatus.pending,
      createdAt: DateTime.utc(2026, 12, 1),
    ),
];

void main() {
  Future<void> pumpDiscoverOnPhone(
    WidgetTester tester, {
    required List<FriendRequest> outgoing,
    required List<PublicUser> searchResults,
  }) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1.0
      ..padding = const FakeViewPadding(top: 36, bottom: 24)
      ..viewPadding = const FakeViewPadding(top: 36, bottom: 24)
      ..viewInsets = FakeViewPadding.zero;
    addTearDown(tester.view.reset);

    final friendsRepo = FakeFriendsRepository(outgoing: outgoing);
    final directoryRepo = FakeUserDirectoryRepository(
      searchResults: searchResults,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await createTestOverrides(
            tokenStorage: InMemoryTokenStorage(testSession),
            httpClientAdapter: FakeHttpAdapter((_) => jsonResponse(meJson)),
          ),
          friendsRepositoryProvider.overrideWithValue(friendsRepo),
          userDirectoryRepositoryProvider.overrideWithValue(directoryRepo),
        ],
        child: const TheGameApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.byType(NetworkScreen), findsOneWidget);
  }

  testWidgets(
    'Discover search results stay visible above the keyboard without double inset',
    (tester) async {
      await pumpDiscoverOnPhone(
        tester,
        outgoing: _manyOutgoingRequests(12),
        searchResults: const [
          PublicUser(id: 'u-sf-1', displayName: 'Sofiii', username: 'sf_one'),
          PublicUser(id: 'u-sf-2', displayName: 'Sami', username: 'sf_two'),
        ],
      );

      final worldBefore = tester.getRect(find.byType(WorldArt));
      final topBarBottom = tester.getRect(find.byType(AppTopBar)).bottom;

      // Simulate the soft keyboard opening while searching in Discover.
      const keyboardHeight = 300.0;
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboardHeight);
      await tester.enterText(
        find.byKey(const Key('network-search-input')),
        'sf',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      await tester.pumpAndSettle();

      final listRect = tester.getRect(find.byType(ListView));
      final firstResultRect = tester.getRect(
        find.byKey(const Key('search-user-u-sf-1')),
      );
      final titleRect = tester.getRect(
        find.descendant(
          of: find.byType(NetworkScreen),
          matching: find.byType(TabTitle),
        ),
      );

      // The world stays full-screen and does not squish with the keyboard.
      expect(tester.getRect(find.byType(WorldArt)), worldBefore);
      // The ListView ends at the top of the keyboard (844 - 300 = 544), not 244.
      expect(listRect.bottom, closeTo(844 - keyboardHeight, 1.0));
      // The first search result sits cleanly inside the visible viewport.
      expect(firstResultRect.top, greaterThanOrEqualTo(topBarBottom));
      expect(firstResultRect.bottom, lessThanOrEqualTo(listRect.bottom));
      // The Discover title is not pushed under the top bar.
      expect(titleRect.top, greaterThanOrEqualTo(topBarBottom));
    },
  );

  testWidgets(
    'searching after scrolling down outgoing requests brings results back to the top',
    (tester) async {
      await pumpDiscoverOnPhone(
        tester,
        outgoing: _manyOutgoingRequests(12),
        searchResults: const [
          PublicUser(id: 'u-sf-1', displayName: 'Sofiii', username: 'sf_one'),
        ],
      );

      // Scroll slightly so the title goes behind the top bar while the search bar is still reachable.
      await tester.drag(find.byType(ListView), const Offset(0, -100));
      await tester.pumpAndSettle();

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.enterText(
        find.byKey(const Key('network-search-input')),
        'sf',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      await tester.pumpAndSettle();

      final topBarBottom = tester.getRect(find.byType(AppTopBar)).bottom;
      final listRect = tester.getRect(find.byType(ListView));
      final firstResultRect = tester.getRect(
        find.byKey(const Key('search-user-u-sf-1')),
      );
      final titleRect = tester.getRect(
        find.descendant(
          of: find.byType(NetworkScreen),
          matching: find.byType(TabTitle),
        ),
      );

      expect(titleRect.top, greaterThanOrEqualTo(topBarBottom));
      expect(firstResultRect.bottom, lessThanOrEqualTo(listRect.bottom));
    },
  );
}
