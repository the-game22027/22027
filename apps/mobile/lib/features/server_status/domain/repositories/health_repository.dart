import 'package:the_game/features/server_status/domain/models/server_health.dart';

/// Port so the status view model and screen can be tested without a server.
abstract interface class HealthRepository {
  Future<ServerHealth> checkServerHealth();
}
