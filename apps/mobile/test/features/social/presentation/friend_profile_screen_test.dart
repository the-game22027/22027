import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/user_profile.dart';
import 'package:the_game/features/social/presentation/views/friend_profile_screen.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';

void main() {
  Future<void> pumpProfile(
    WidgetTester tester, {
    required Locale locale,
    required UserProfile profile,
    required FakeFriendsRepository friendsRepo,
    required FakeBlocksRepository blocksRepo,
  }) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final directoryRepo = FakeUserDirectoryRepository(
      profiles: {profile.user.id: profile},
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendsRepositoryProvider.overrideWithValue(friendsRepo),
          blocksRepositoryProvider.overrideWithValue(blocksRepo),
          userDirectoryRepositoryProvider.overrideWithValue(directoryRepo),
        ],
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FriendProfileScreen(
            userId: profile.user.id,
            onPlayWith: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders Arabic friend profile and confirms removing friend', (
    tester,
  ) async {
    final friendsRepo = FakeFriendsRepository();
    final blocksRepo = FakeBlocksRepository();
    const profile = UserProfile(
      user: PublicUser(
        id: 'u-1',
        displayName: 'كريم سامي',
        username: 'karim_10',
      ),
      relationship: UserRelationship.friends,
    );

    await pumpProfile(
      tester,
      locale: const Locale('ar'),
      profile: profile,
      friendsRepo: friendsRepo,
      blocksRepo: blocksRepo,
    );

    await expectLater(
      find.byType(FriendProfileScreen),
      matchesGoldenFile('goldens/friend_profile_ar.png'),
    );

    await tester.tap(find.byKey(const Key('profile-remove-friend')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-remove-friend')));
    await tester.pumpAndSettle();

    expect(friendsRepo.removedUserIds, ['u-1']);
  });

  testWidgets('renders English friend profile golden', (tester) async {
    final friendsRepo = FakeFriendsRepository();
    final blocksRepo = FakeBlocksRepository();
    const profile = UserProfile(
      user: PublicUser(
        id: 'u-1',
        displayName: 'Karim Samy',
        username: 'karim_10',
      ),
      relationship: UserRelationship.friends,
    );

    await pumpProfile(
      tester,
      locale: const Locale('en'),
      profile: profile,
      friendsRepo: friendsRepo,
      blocksRepo: blocksRepo,
    );

    await expectLater(
      find.byType(FriendProfileScreen),
      matchesGoldenFile('goldens/friend_profile_en.png'),
    );
  });
}
