import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/avatar_report_reason.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/domain/models/user_profile.dart';
import 'package:the_game/features/social/domain/repositories/blocks_repository.dart';
import 'package:the_game/features/social/domain/repositories/friends_repository.dart';
import 'package:the_game/features/social/domain/repositories/user_directory_repository.dart';

class FakeFriendsRepository implements FriendsRepository {
  FakeFriendsRepository({
    List<ConnectedUser>? friends,
    List<FriendRequest>? incoming,
    List<FriendRequest>? outgoing,
  }) : friends = List.of(friends ?? const []),
       incoming = List.of(incoming ?? const []),
       outgoing = List.of(outgoing ?? const []);

  final List<ConnectedUser> friends;
  final List<FriendRequest> incoming;
  final List<FriendRequest> outgoing;
  final List<String> sentToUserIds = [];
  final List<String> acceptedIds = [];
  final List<String> declinedIds = [];
  final List<String> cancelledIds = [];
  final List<String> removedUserIds = [];

  @override
  Future<SocialPage<ConnectedUser>> listFriends({
    int? limit,
    String? cursor,
  }) async => SocialPage(items: List.unmodifiable(friends), nextCursor: null);

  @override
  Future<SocialPage<FriendRequest>> listFriendRequests(
    FriendRequestDirection direction, {
    int? limit,
    String? cursor,
  }) async => SocialPage(
    items: List.unmodifiable(
      direction == FriendRequestDirection.incoming ? incoming : outgoing,
    ),
    nextCursor: null,
  );

  @override
  Future<FriendRequest> sendFriendRequest(
    String userId, {
    String? idempotencyKey,
  }) async {
    sentToUserIds.add(userId);
    final req = FriendRequest(
      id: 'req-new-$userId',
      from: const PublicUser(id: 'me', displayName: 'Me', username: 'me'),
      to: PublicUser(id: userId, displayName: userId),
      status: FriendRequestStatus.pending,
      createdAt: DateTime.utc(2026, 11, 20),
    );
    outgoing.add(req);
    return req;
  }

  @override
  Future<FriendRequest> acceptFriendRequest(String requestId) async {
    acceptedIds.add(requestId);
    final index = incoming.indexWhere((req) => req.id == requestId);
    final req = incoming.removeAt(index);
    friends.add(ConnectedUser(user: req.from, since: DateTime.utc(2026, 11)));
    return req.copyWith(status: FriendRequestStatus.accepted);
  }

  @override
  Future<FriendRequest> declineFriendRequest(String requestId) async {
    declinedIds.add(requestId);
    final index = incoming.indexWhere((req) => req.id == requestId);
    final req = incoming.removeAt(index);
    return req.copyWith(status: FriendRequestStatus.declined);
  }

  @override
  Future<void> cancelFriendRequest(String requestId) async {
    cancelledIds.add(requestId);
    outgoing.removeWhere((req) => req.id == requestId);
  }

  @override
  Future<void> removeFriend(String userId) async {
    removedUserIds.add(userId);
    friends.removeWhere((friend) => friend.user.id == userId);
  }
}

class FakeBlocksRepository implements BlocksRepository {
  final List<String> blockedUserIds = [];

  @override
  Future<void> blockUser(String userId) async => blockedUserIds.add(userId);

  @override
  Future<void> unblockUser(String userId) async =>
      blockedUserIds.remove(userId);

  @override
  Future<SocialPage<ConnectedUser>> listBlockedUsers({
    int? limit,
    String? cursor,
  }) async => const SocialPage(items: [], nextCursor: null);
}

class FakeUserDirectoryRepository implements UserDirectoryRepository {
  FakeUserDirectoryRepository({
    this.searchResults = const [],
    Map<String, UserProfile>? profiles,
  }) : profiles = Map.of(profiles ?? const {});

  final List<PublicUser> searchResults;
  final Map<String, UserProfile> profiles;
  final List<(String userId, AvatarReportReason reason)> reportedAvatars = [];

  @override
  Future<SocialPage<PublicUser>> searchUsers(
    String query, {
    int? limit,
    String? cursor,
  }) async => SocialPage(items: searchResults, nextCursor: null);

  @override
  Future<UserProfile> fetchUserProfile(String userId) async =>
      profiles[userId]!;

  @override
  Future<String> reportAvatar(
    String userId, {
    required AvatarReportReason reason,
    String? note,
  }) async {
    reportedAvatars.add((userId, reason));
    return 'report-${reportedAvatars.length}';
  }
}
