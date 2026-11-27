import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// Block endpoints on the generated `SocialApi` (API §6.9). Returns DTOs, throws `AppError`.
class BlocksService {
  const BlocksService(this._socialApi);

  final SocialApi _socialApi;

  Future<void> blockUser(String userId) => sendRequestWithoutData(
    () => _socialApi.myConnectionsControllerBlockV1(userId: userId),
  );

  Future<void> unblockUser(String userId) => sendRequestWithoutData(
    () => _socialApi.myConnectionsControllerUnblockV1(userId: userId),
  );

  Future<ConnectedUserPageDto> listBlockedUsers({int? limit, String? cursor}) =>
      sendRequestAndReadData(
        () => _socialApi.myConnectionsControllerBlocksV1(
          limit: limit,
          cursor: cursor,
        ),
      );
}
