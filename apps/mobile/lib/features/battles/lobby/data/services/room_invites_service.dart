import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// The room invite endpoints of the generated client (API §6.7). Returns DTOs, throws
/// `AppError`.
class RoomInvitesService {
  const RoomInvitesService(this._roomsApi);

  final BattleRoomsApi _roomsApi;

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
