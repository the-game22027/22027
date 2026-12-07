import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/avatar_report_reason.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/user_profile.dart';
import 'package:the_game/features/social/presentation/views/friend_profile_screen.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';

Future<void> _pumpFriendProfile(
  WidgetTester tester, {
  required FakeUserDirectoryRepository directory,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        userDirectoryRepositoryProvider.overrideWithValue(directory),
        friendsRepositoryProvider.overrideWithValue(FakeFriendsRepository()),
        blocksRepositoryProvider.overrideWithValue(FakeBlocksRepository()),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildNightMatchTheme(),
        home: const FriendProfileScreen(userId: 'u-2'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('hides report photo button when player has no avatar', (
    tester,
  ) async {
    final directory = FakeUserDirectoryRepository(
      profiles: {
        'u-2': const UserProfile(
          user: PublicUser(id: 'u-2', displayName: 'كريم سامي'),
          relationship: UserRelationship.friends,
        ),
      },
    );

    await _pumpFriendProfile(tester, directory: directory);

    expect(find.byKey(const Key('profile-report-avatar')), findsNothing);
  });

  testWidgets('reports another player photo with chosen reason', (
    tester,
  ) async {
    final directory = FakeUserDirectoryRepository(
      profiles: {
        'u-2': const UserProfile(
          user: PublicUser(
            id: 'u-2',
            displayName: 'كريم سامي',
            avatarUrl: 'https://media.example.test/avatars/u-2/pic.webp',
          ),
          relationship: UserRelationship.friends,
        ),
      },
    );

    await _pumpFriendProfile(tester, directory: directory);

    final reportButton = find.byKey(const Key('profile-report-avatar'));
    expect(reportButton, findsOneWidget);

    await tester.tap(reportButton);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('avatar-report-reason-offensive')));
    await tester.pumpAndSettle();

    expect(directory.reportedAvatars, [('u-2', AvatarReportReason.offensive)]);
  });
}
