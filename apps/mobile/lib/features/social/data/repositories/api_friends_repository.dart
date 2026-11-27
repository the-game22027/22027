import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/features/social/data/mappers/social_mappers.dart';
import 'package:the_game/features/social/data/services/friends_service.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/domain/repositories/friends_repository.dart';
import 'package:uuid/uuid.dart';

/// [FriendsRepository] over the REST API. Refusals are thrown as
/// `KnownProblemError<SocialFailureReason>`.
class ApiFriendsRepository implements FriendsRepository {
  ApiFriendsRepository(this._service, {String Function()? createIdempotencyKey})
    : _createIdempotencyKey = createIdempotencyKey ?? const Uuid().v4;

  final FriendsService _service;
  final String Function() _createIdempotencyKey;

  @override
  Future<FriendRequest> sendFriendRequest(
    String userId, {
    String? idempotencyKey,
  }) async => convertFriendRequest(
    await _convertSocialProblems(
      () => _service.sendFriendRequest(
        userId: userId,
        idempotencyKey: idempotencyKey ?? _createIdempotencyKey(),
      ),
    ),
  );

  @override
  Future<SocialPage<FriendRequest>> listFriendRequests(
    FriendRequestDirection direction, {
    int? limit,
    String? cursor,
  }) async => convertFriendRequestPage(
    await _convertSocialProblems(
      () => _service.listFriendRequests(
        direction: convertFriendRequestDirectionToCode(direction),
        limit: limit,
        cursor: cursor,
      ),
    ),
  );

  @override
  Future<FriendRequest> acceptFriendRequest(String requestId) async =>
      convertFriendRequest(
        await _convertSocialProblems(
          () => _service.acceptFriendRequest(requestId),
        ),
      );

  @override
  Future<FriendRequest> declineFriendRequest(String requestId) async =>
      convertFriendRequest(
        await _convertSocialProblems(
          () => _service.declineFriendRequest(requestId),
        ),
      );

  @override
  Future<void> cancelFriendRequest(String requestId) =>
      _convertSocialProblems(() => _service.cancelFriendRequest(requestId));

  @override
  Future<SocialPage<ConnectedUser>> listFriends({
    int? limit,
    String? cursor,
  }) async => convertConnectedUserPage(
    await _convertSocialProblems(
      () => _service.listFriends(limit: limit, cursor: cursor),
    ),
  );

  @override
  Future<void> removeFriend(String userId) =>
      _convertSocialProblems(() => _service.removeFriend(userId));

  Future<T> _convertSocialProblems<T>(Future<T> Function() request) =>
      convertKnownProblems(
        request,
        (problem) => findReasonByCode(problem, socialFailureReasonsByCode),
      );
}
