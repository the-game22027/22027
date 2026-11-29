import 'package:the_game/features/account/data/mappers/account_mappers.dart';
import 'package:the_game/features/account/data/services/sessions_service.dart';
import 'package:the_game/features/account/domain/models/player_session.dart';
import 'package:the_game/features/account/domain/repositories/sessions_repository.dart';

/// [SessionsRepository] over the REST API.
class ApiSessionsRepository implements SessionsRepository {
  const ApiSessionsRepository(this._service);

  final SessionsService _service;

  @override
  Future<List<PlayerSession>> fetchSignedInSessions() async => [
    for (final session in await _service.fetchSessions())
      convertSessionInfo(session),
  ];

  @override
  Future<void> revokeSessionOnServer(String sessionId) =>
      _service.revokeSession(sessionId);

  @override
  Future<void> revokeCurrentSessionOnServer() => _service.logOut();

  @override
  Future<void> revokeSessionOfAccessToken(String accessToken) =>
      _service.logOutSessionOfAccessToken(accessToken);
}
