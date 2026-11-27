import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// Friend and friend-request endpoints on the generated `SocialApi` (API §6.9). Returns DTOs,
/// throws `AppError`.
class FriendsService {
  const FriendsService(this._socialApi);

  final SocialApi _socialApi;

  Future<FriendRequestDto> sendFriendRequest({
    required String userId,
    required String idempotencyKey,
  }) => sendRequestAndReadData(
    () => _socialApi.friendRequestsControllerSendV1(
      sendFriendRequestDto: SendFriendRequestDto(userId: userId),
      headers: {'Idempotency-Key': idempotencyKey},
    ),
  );

  Future<FriendRequestPageDto> listFriendRequests({
    required String direction,
    int? limit,
    String? cursor,
  }) => sendRequestAndReadData(
    () => _socialApi.friendRequestsControllerListV1(
      direction: direction,
      limit: limit,
      cursor: cursor,
    ),
  );

  Future<FriendRequestDto> acceptFriendRequest(String requestId) =>
      sendRequestAndReadData(
        () => _socialApi.friendRequestsControllerAcceptV1(requestId: requestId),
      );

  Future<FriendRequestDto> declineFriendRequest(String requestId) =>
      sendRequestAndReadData(
        () =>
            _socialApi.friendRequestsControllerDeclineV1(requestId: requestId),
      );

  Future<void> cancelFriendRequest(String requestId) => sendRequestWithoutData(
    () => _socialApi.friendRequestsControllerCancelV1(requestId: requestId),
  );

  Future<ConnectedUserPageDto> listFriends({int? limit, String? cursor}) =>
      sendRequestAndReadData(
        () => _socialApi.myConnectionsControllerFriendsV1(
          limit: limit,
          cursor: cursor,
        ),
      );

  Future<void> removeFriend(String userId) => sendRequestWithoutData(
    () => _socialApi.myConnectionsControllerUnfriendV1(userId: userId),
  );
}
