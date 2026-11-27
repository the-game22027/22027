/// Read-only social data for screens, one provider per query. Later pages come from the
/// repositories with the `nextCursor`.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/domain/models/user_profile.dart';
import 'package:the_game/features/social/social_providers.dart';

final friendsProvider = FutureProvider.autoDispose<SocialPage<ConnectedUser>>(
  (ref) => ref.watch(friendsRepositoryProvider).listFriends(),
);

final blockedUsersProvider =
    FutureProvider.autoDispose<SocialPage<ConnectedUser>>(
      (ref) => ref.watch(blocksRepositoryProvider).listBlockedUsers(),
    );

final friendRequestsProvider = FutureProvider.autoDispose
    .family<SocialPage<FriendRequest>, FriendRequestDirection>(
      (ref, direction) =>
          ref.watch(friendsRepositoryProvider).listFriendRequests(direction),
    );

final userProfileProvider = FutureProvider.autoDispose
    .family<UserProfile, String>(
      (ref, userId) =>
          ref.watch(userDirectoryRepositoryProvider).fetchUserProfile(userId),
    );

/// Search results for [query]; the screen decides when to search (the server wants 2 to 50
/// characters and limits searches to 30 per minute).
final userSearchProvider = FutureProvider.autoDispose
    .family<SocialPage<PublicUser>, String>(
      (ref, query) =>
          ref.watch(userDirectoryRepositoryProvider).searchUsers(query),
    );
