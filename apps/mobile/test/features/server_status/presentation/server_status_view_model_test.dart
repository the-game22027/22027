import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/server_status/domain/models/server_health.dart';
import 'package:the_game/features/server_status/domain/repositories/health_repository.dart';
import 'package:the_game/features/server_status/presentation/view_models/server_status_view_model.dart';
import 'package:the_game/features/server_status/server_status_providers.dart';

class _FakeHealthRepository implements HealthRepository {
  _FakeHealthRepository(this.health);

  ServerHealth health;
  int checkCount = 0;

  @override
  Future<ServerHealth> checkServerHealth() async {
    checkCount += 1;
    return health;
  }
}

void main() {
  test('loads server health and reloads on checkAgain', () async {
    final repository = _FakeHealthRepository(ServerHealth.down);
    final container = ProviderContainer(
      overrides: [healthRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.listen(serverStatusViewModelProvider, (_, _) {});

    expect(
      await container.read(serverStatusViewModelProvider.future),
      ServerHealth.down,
    );

    repository.health = ServerHealth.up;
    container.read(serverStatusViewModelProvider.notifier).checkAgain();

    expect(
      await container.read(serverStatusViewModelProvider.future),
      ServerHealth.up,
    );
    expect(repository.checkCount, 2);
  });
}
