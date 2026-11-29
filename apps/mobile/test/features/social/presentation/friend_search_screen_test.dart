import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/views/friend_search_screen.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';

void main() {
  Future<void> pumpSearch(
    WidgetTester tester, {
    required Locale locale,
    required String initialQuery,
    required FakeFriendsRepository friendsRepo,
    required FakeUserDirectoryRepository directoryRepo,
  }) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendsRepositoryProvider.overrideWithValue(friendsRepo),
          userDirectoryRepositoryProvider.overrideWithValue(directoryRepo),
        ],
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FriendSearchScreen(initialQuery: initialQuery),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders Arabic search results and sends a friend request', (
    tester,
  ) async {
    final friendsRepo = FakeFriendsRepository(
      friends: [
        ConnectedUser(
          user: const PublicUser(
            id: 'a',
            displayName: 'كريم سامي',
            username: 'karim_10',
          ),
          since: DateTime.utc(2026, 11),
        ),
      ],
      incoming: [
        FriendRequest(
          id: 'req-c',
          from: const PublicUser(
            id: 'c',
            displayName: 'كريمة علي',
            username: 'karima.a',
          ),
          to: const PublicUser(id: 'me', displayName: 'Me'),
          status: FriendRequestStatus.pending,
          createdAt: DateTime.utc(2026, 11),
        ),
      ],
    );
    final directoryRepo = FakeUserDirectoryRepository(
      searchResults: const [
        PublicUser(id: 'a', displayName: 'كريم سامي', username: 'karim_10'),
        PublicUser(id: 'b', displayName: 'كريم مصطفى', username: 'kmostafa'),
        PublicUser(id: 'c', displayName: 'كريمة علي', username: 'karima.a'),
      ],
    );

    await pumpSearch(
      tester,
      locale: const Locale('ar'),
      initialQuery: 'كري',
      friendsRepo: friendsRepo,
      directoryRepo: directoryRepo,
    );

    await expectLater(
      find.byType(FriendSearchScreen),
      matchesGoldenFile('goldens/friend_search_ar.png'),
    );

    await tester.tap(find.byKey(const Key('search-action-b')));
    await tester.pumpAndSettle();

    expect(friendsRepo.sentToUserIds, ['b']);
  });

  testWidgets('renders English search results golden', (tester) async {
    final friendsRepo = FakeFriendsRepository(
      friends: [
        ConnectedUser(
          user: const PublicUser(
            id: 'a',
            displayName: 'Karim Samy',
            username: 'karim_10',
          ),
          since: DateTime.utc(2026, 11),
        ),
      ],
    );
    final directoryRepo = FakeUserDirectoryRepository(
      searchResults: const [
        PublicUser(id: 'a', displayName: 'Karim Samy', username: 'karim_10'),
        PublicUser(id: 'b', displayName: 'Karim Mostafa', username: 'kmostafa'),
      ],
    );

    await pumpSearch(
      tester,
      locale: const Locale('en'),
      initialQuery: 'ka',
      friendsRepo: friendsRepo,
      directoryRepo: directoryRepo,
    );

    await expectLater(
      find.byType(FriendSearchScreen),
      matchesGoldenFile('goldens/friend_search_en.png'),
    );
  });
}
