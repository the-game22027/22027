import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';

part 'user_profile.freezed.dart';

/// Another player's public profile and how the signed-in player relates to them.
@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required PublicUser user,
    required UserRelationship relationship,

    /// The pending friend request between the two players, for accept, decline or cancel.
    String? requestId,
  }) = _UserProfile;
}
