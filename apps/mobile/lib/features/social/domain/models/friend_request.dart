import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';

part 'friend_request.freezed.dart';

/// A friend request sent from one player to another.
@freezed
abstract class FriendRequest with _$FriendRequest {
  const factory FriendRequest({
    required String id,
    required PublicUser from,
    required PublicUser to,
    required FriendRequestStatus status,
    required DateTime createdAt,
  }) = _FriendRequest;
}
