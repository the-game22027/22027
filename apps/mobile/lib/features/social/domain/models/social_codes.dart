/// Codes and failure reasons for friends, blocks and user search (API §4, §5 "Social", §6.9).
library;

enum UserRelationship {
  self,
  none,
  friends,
  requestSent,
  requestReceived,
  unknown,
}

enum FriendRequestDirection { incoming, outgoing }

enum FriendRequestStatus { pending, accepted, declined, cancelled, unknown }

/// Why the server refused a social action (`docs/api/API.md` §4).
enum SocialFailureReason {
  friendRequestExists,
  alreadyFriends,
  friendRequestNotFound,
  friendRequestNotPending,
  userNotFound,
  cannotTargetYourself,
  idempotencyKeyReused,
}

const socialFailureReasonsByCode = {
  'FRIEND_REQUEST_EXISTS': SocialFailureReason.friendRequestExists,
  'ALREADY_FRIENDS': SocialFailureReason.alreadyFriends,
  'FRIEND_REQUEST_NOT_FOUND': SocialFailureReason.friendRequestNotFound,
  'FRIEND_REQUEST_NOT_PENDING': SocialFailureReason.friendRequestNotPending,
  'USER_NOT_FOUND': SocialFailureReason.userNotFound,
  'CANNOT_TARGET_YOURSELF': SocialFailureReason.cannotTargetYourself,
  'IDEMPOTENCY_KEY_REUSED': SocialFailureReason.idempotencyKeyReused,
};
