import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/domain/models/user_profile.dart';
import 'package:the_game/features/social/presentation/views/friend_profile_screen.dart';
import 'package:the_game/features/social/presentation/views/friend_search_screen.dart';
import 'package:the_game/features/social/social_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/fake_social_repositories.dart';

class _ControllableDirectoryRepo extends FakeUserDirectoryRepository {
  Completer<SocialPage<PublicUser>>? searchCompleter;
  Completer<UserProfile>? profileCompleter;
  Object? searchError;
  Object? profileError;

  @override
  Future<SocialPage<PublicUser>> searchUsers(
    String query, {
    int? limit,
    String? cursor,
  }) async {
    if (searchCompleter case final completer?) return completer.future;
    if (searchError case final error?) throw error;
    return super.searchUsers(query, limit: limit, cursor: cursor);
  }

  @override
  Future<UserProfile> fetchUserProfile(String userId) async {
    if (profileCompleter case final completer?) return completer.future;
    if (profileError case final error?) throw error;
    return super.fetchUserProfile(userId);
  }
}

Widget _wrap(Widget child, List<Override> overrides) => ProviderScope(
  key: UniqueKey(),
  retry: (_, _) => null,
  overrides: overrides,
  child: MaterialApp(
    theme: buildNightMatchTheme(),
    locale: const Locale('ar'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

void main() {
  testWidgets('FriendSearchScreen covers loading, empty, error and offline', (
    tester,
  ) async {
    final dir = _ControllableDirectoryRepo()
      ..searchCompleter = Completer<SocialPage<PublicUser>>();
    final friends = FakeFriendsRepository();

    await tester.pumpWidget(
      _wrap(const FriendSearchScreen(initialQuery: 'ka'), [
        friendsRepositoryProvider.overrideWithValue(friends),
        userDirectoryRepositoryProvider.overrideWithValue(dir),
      ]),
    );
    expect(find.byType(LoadingCards), findsOneWidget);

    dir.searchCompleter!.complete(
      const SocialPage(items: [], nextCursor: null),
    );
    await tester.pumpAndSettle();
    expect(find.byType(EmptyState), findsOneWidget);

    dir
      ..searchCompleter = null
      ..searchError = const ServerUnreachableError();
    await tester.pumpWidget(
      _wrap(const FriendSearchScreen(initialQuery: 'zz'), [
        friendsRepositoryProvider.overrideWithValue(friends),
        userDirectoryRepositoryProvider.overrideWithValue(dir),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.byType(ErrorCard), findsOneWidget);
  });

  testWidgets(
    'FriendProfileScreen covers loading, offline, and play callback',
    (tester) async {
      final dir = _ControllableDirectoryRepo()
        ..profileCompleter = Completer<UserProfile>();
      PublicUser? playedWith;

      await tester.pumpWidget(
        _wrap(
          FriendProfileScreen(
            userId: 'u-1',
            onPlayWith: (user) => playedWith = user,
          ),
          [userDirectoryRepositoryProvider.overrideWithValue(dir)],
        ),
      );
      expect(find.byType(LoadingCards), findsOneWidget);

      dir.profileCompleter!.complete(
        const UserProfile(
          user: PublicUser(id: 'u-1', displayName: 'كريم سامي'),
          relationship: UserRelationship.friends,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profile-play-with')));
      expect(playedWith?.id, 'u-1');

      dir
        ..profileCompleter = null
        ..profileError = const ServerUnreachableError();
      await tester.pumpWidget(
        _wrap(const FriendProfileScreen(userId: 'u-2'), [
          userDirectoryRepositoryProvider.overrideWithValue(dir),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byType(ErrorCard), findsOneWidget);
    },
  );
}
