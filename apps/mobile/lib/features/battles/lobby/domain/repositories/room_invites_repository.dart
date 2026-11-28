import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite.dart';

/// In-app room invites over REST (API §6.7). New invites also arrive on the battles socket as
/// `room:invite`, and `room:invite-cancelled` ends one early.
///
/// Refusals are `AppError` codes: `ROOM_NOT_FOUND` (not a member), `ROOM_NOT_IN_LOBBY`,
/// `ROOM_FULL`, `TOO_MANY_INVITEES`, `RATE_LIMITED`.
abstract interface class RoomInvitesRepository {
  /// Invites friends to [roomId], which you are in; one outcome per id, in the order sent.
  Future<List<InviteOutcome>> inviteFriendsToRoom(
    String roomId,
    List<String> userIds,
  );

  /// Invites waiting for you, newest first. Accepting one is joining its room by code.
  Future<List<RoomInvite>> fetchWaitingInvites();

  /// Declines silently: the friend is not told. Repeating it is fine.
  Future<void> declineInvite(String inviteId);

  /// Your friends, the ones you can invite (`GET /v1/me/friends`), in the server's order.
  Future<List<PublicUser>> fetchFriendsToInvite();
}
