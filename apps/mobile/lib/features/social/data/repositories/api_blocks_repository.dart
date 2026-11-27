import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/features/social/data/mappers/social_mappers.dart';
import 'package:the_game/features/social/data/services/blocks_service.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/domain/repositories/blocks_repository.dart';

/// [BlocksRepository] over the REST API.
class ApiBlocksRepository implements BlocksRepository {
  const ApiBlocksRepository(this._service);

  final BlocksService _service;

  @override
  Future<void> blockUser(String userId) =>
      _convertSocialProblems(() => _service.blockUser(userId));

  @override
  Future<void> unblockUser(String userId) =>
      _convertSocialProblems(() => _service.unblockUser(userId));

  @override
  Future<SocialPage<ConnectedUser>> listBlockedUsers({
    int? limit,
    String? cursor,
  }) async => convertConnectedUserPage(
    await _convertSocialProblems(
      () => _service.listBlockedUsers(limit: limit, cursor: cursor),
    ),
  );

  Future<T> _convertSocialProblems<T>(Future<T> Function() request) =>
      convertKnownProblems(
        request,
        (problem) => findReasonByCode(problem, socialFailureReasonsByCode),
      );
}
