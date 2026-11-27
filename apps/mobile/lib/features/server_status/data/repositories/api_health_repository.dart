import 'package:the_game/features/server_status/data/services/health_service.dart';
import 'package:the_game/features/server_status/domain/models/server_health.dart';
import 'package:the_game/features/server_status/domain/repositories/health_repository.dart';

/// [HealthRepository] over the backend readiness endpoint.
class ApiHealthRepository implements HealthRepository {
  const ApiHealthRepository(this._service);

  final HealthService _service;

  /// `/health/ready` answers `503` with a Terminus body (not problem+json) when Postgres or
  /// Redis is down (API §6.11), so only a 200 means "up".
  @override
  Future<ServerHealth> checkServerHealth() async {
    final statusCode = await _service.fetchReadinessStatusCode();
    return statusCode == 200 ? ServerHealth.up : ServerHealth.down;
  }
}
