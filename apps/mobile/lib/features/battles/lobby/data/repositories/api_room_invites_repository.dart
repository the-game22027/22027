import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/core/network/public_user_mapper.dart';
import 'package:the_game/features/battles/lobby/data/mappers/room_invite_mappers.dart';
import 'package:the_game/features/battles/lobby/data/services/room_invites_service.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite.dart';
import 'package:the_game/features/battles/lobby/domain/repositories/room_invites_repository.dart';

/// [RoomInvitesRepository] over the REST API.
class ApiRoomInvitesRepository implements RoomInvitesRepository {
  const ApiRoomInvitesRepository(this._service);

  final RoomInvitesService _service;

  @override
  Future<List<InviteOutcome>> inviteFriendsToRoom(
    String roomId,
    List<String> userIds,
  ) async {
    final answer = await _service.inviteFriends(roomId, userIds);
    return [
      for (final outcome in answer.results) convertInviteOutcome(outcome),
    ];
  }

  @override
  Future<List<RoomInvite>> fetchWaitingInvites() async {
    final answer = await _service.fetchWaitingInvites();
    return [for (final invite in answer.items) convertRoomInvite(invite)];
  }

  @override
  Future<void> declineInvite(String inviteId) =>
      _service.declineInvite(inviteId);

  @override
  Future<List<PublicUser>> fetchFriendsToInvite() async {
    final friends = <PublicUser>[];
    String? cursor;
    for (var page = 0; page < _maxFriendPages; page++) {
      final answer = await _service.fetchFriendsPage(cursor: cursor);
      friends.addAll(
        answer.items.map((friend) => convertPublicUser(friend.user)),
      );
      cursor = answer.nextCursor;
      if (cursor == null) break;
    }
    return friends;
  }
}

/// 200 friends at most in the invite sheet; the search covers them.
const _maxFriendPages = 4;
