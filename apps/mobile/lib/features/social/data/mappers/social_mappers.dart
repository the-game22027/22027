import 'package:api_client/api_client.dart';

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/core/network/public_user_mapper.dart';
import 'package:the_game/core/time/parse_server_timestamp.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/domain/models/user_profile.dart';

String convertFriendRequestDirectionToCode(FriendRequestDirection direction) =>
    switch (direction) {
      FriendRequestDirection.incoming => 'incoming',
      FriendRequestDirection.outgoing => 'outgoing',
    };

FriendRequest convertFriendRequest(FriendRequestDto request) => FriendRequest(
  id: request.id,
  from: convertPublicUser(request.from),
  to: convertPublicUser(request.to),
  status: switch (request.status) {
    FriendRequestDtoStatusEnum.PENDING => FriendRequestStatus.pending,
    FriendRequestDtoStatusEnum.ACCEPTED => FriendRequestStatus.accepted,
    FriendRequestDtoStatusEnum.DECLINED => FriendRequestStatus.declined,
    FriendRequestDtoStatusEnum.CANCELLED => FriendRequestStatus.cancelled,
    FriendRequestDtoStatusEnum.unknownDefaultOpenApi =>
      FriendRequestStatus.unknown,
  },
  createdAt: parseServerTimestamp(request.createdAt),
);

SocialPage<FriendRequest> convertFriendRequestPage(FriendRequestPageDto page) =>
    SocialPage(
      items: [for (final item in page.items) convertFriendRequest(item)],
      nextCursor: page.nextCursor,
    );

SocialPage<ConnectedUser> convertConnectedUserPage(ConnectedUserPageDto page) =>
    SocialPage(
      items: [
        for (final item in page.items)
          ConnectedUser(
            user: convertPublicUser(item.user),
            since: parseServerTimestamp(item.since),
          ),
      ],
      nextCursor: page.nextCursor,
    );

SocialPage<PublicUser> convertPublicUserPage(UserSearchPageDto page) =>
    SocialPage(
      items: [for (final user in page.items) convertPublicUser(user)],
      nextCursor: page.nextCursor,
    );

UserProfile convertUserProfile(UserProfileDto profile) => UserProfile(
  user: PublicUser(
    id: profile.id,
    displayName: profile.displayName,
    username: profile.username,
    avatarUrl: profile.avatarUrl,
  ),
  relationship: switch (profile.relationship) {
    UserProfileDtoRelationshipEnum.SELF => UserRelationship.self,
    UserProfileDtoRelationshipEnum.NONE => UserRelationship.none,
    UserProfileDtoRelationshipEnum.FRIENDS => UserRelationship.friends,
    UserProfileDtoRelationshipEnum.REQUEST_SENT => UserRelationship.requestSent,
    UserProfileDtoRelationshipEnum.REQUEST_RECEIVED =>
      UserRelationship.requestReceived,
    UserProfileDtoRelationshipEnum.unknownDefaultOpenApi =>
      UserRelationship.unknown,
  },
  requestId: profile.requestId,
);
