import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// The room endpoints of the generated client (API §6). Returns DTOs, throws `AppError`.
class RoomsService {
  const RoomsService({
    required BattleRoomsApi roomsApi,
    required BattlesApi battlesApi,
  }) : _roomsApi = roomsApi,
       _battlesApi = battlesApi;

  final BattleRoomsApi _roomsApi;
  final BattlesApi _battlesApi;

  Future<BattleTopicsDto> fetchTopics(String gameTypeCode) =>
      sendRequestAndReadData(
        () => _battlesApi.battlesControllerTopicsV1(gameType: gameTypeCode),
      );

  Future<BattleRoomDto> createRoom(CreateBattleRoomDto room) =>
      sendRequestAndReadData(
        () => _roomsApi.roomsControllerCreateV1(createBattleRoomDto: room),
      );

  Future<BattleRoomDto> joinRoom(String code) => sendRequestAndReadData(
    () => _roomsApi.roomsControllerJoinV1(
      joinBattleRoomDto: JoinBattleRoomDto(code: code),
    ),
  );

  Future<BattleRoomDto> fetchRoom(String roomId) => sendRequestAndReadData(
    () => _roomsApi.roomsControllerGetV1(roomId: roomId),
  );

  Future<BattleRoomDto> updateRoom(String roomId, UpdateBattleRoomDto change) =>
      sendRequestAndReadData(
        () => _roomsApi.roomsControllerUpdateV1(
          roomId: roomId,
          updateBattleRoomDto: change,
        ),
      );

  Future<RoomBattleStartedDto> startBattle(String roomId) =>
      sendRequestAndReadData(
        () => _roomsApi.roomsControllerStartV1(roomId: roomId),
      );

  Future<void> leaveRoom(String roomId, String userId) =>
      sendRequestWithoutData(
        () => _roomsApi.roomsControllerLeaveV1(roomId: roomId, userId: userId),
      );

  Future<void> closeRoom(String roomId) => sendRequestWithoutData(
    () => _roomsApi.roomsControllerCloseV1(roomId: roomId),
  );
}
