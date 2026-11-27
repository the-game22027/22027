import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// The room invite endpoints of the generated client (API §6.7), and the friends list to
/// pick from. Returns DTOs, throws
/// `AppError`.
class RoomInvitesService {
  const RoomInvitesService(this._roomsApi, this._socialApi);

  final BattleRoomsApi _roomsApi;
  final SocialApi _socialApi;

  /// One page of your friends (API §6.9), to pick whom to invite.
  Future<ConnectedUserPageDto> fetchFriendsPage({String? cursor}) =>
      sendRequestAndReadData(
        () => _socialApi.myConnectionsControllerFriendsV1(
          limit: 50,
          cursor: cursor,
        ),
      );

  Future<InviteResultsDto> inviteFriends(String roomId, List<String> userIds) =>
      sendRequestAndReadData(
        () => _roomsApi.roomInvitesControllerInviteV1(
          roomId: roomId,
          inviteFriendsToRoomDto: InviteFriendsToRoomDto(userIds: userIds),
        ),
      );

  Future<RoomInvitesDto> fetchWaitingInvites() =>
      sendRequestAndReadData(_roomsApi.roomInvitesControllerListWaitingV1);

  Future<void> declineInvite(String inviteId) => sendRequestWithoutData(
    () => _roomsApi.roomInvitesControllerDeclineV1(inviteId: inviteId),
  );
}
