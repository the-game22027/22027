import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/session/player_profile_revision.dart';
import 'package:the_game/features/home/domain/models/player_profile.dart';
import 'package:the_game/features/home/domain/repositories/home_repository.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/presentation/view_models/home_view_model.dart';

class _FakeHomeRepository implements HomeRepository {
  PlayerProfile profile = const PlayerProfile(
    displayName: 'Alice',
    locale: 'en',
  );
  Object? failure;
  int calls = 0;

  @override
  Future<PlayerProfile> fetchCurrentPlayerProfile() async {
    calls++;
    await Future<void>.delayed(Duration.zero);
    if (failure case final error?) throw error;
    return profile;
  }
}

void main() {
  test('loads the profile and refetches on profile revision changes', () async {
    final repository = _FakeHomeRepository();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [homeRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.listen(currentPlayerProfileProvider, (_, _) {});

    final first = await container.read(currentPlayerProfileProvider.future);
    expect(first.displayName, 'Alice');
    expect(repository.calls, 1);

    repository.profile = const PlayerProfile(
      displayName: 'Alice 2',
      locale: 'ar',
    );
    container
        .read(playerProfileRevisionProvider.notifier)
        .recordProfileChange();
    final updated = await container.read(currentPlayerProfileProvider.future);

    expect(updated, const PlayerProfile(displayName: 'Alice 2', locale: 'ar'));
    expect(repository.calls, 2);
  });

  test('propagates repository failures', () async {
    final repository = _FakeHomeRepository()
      ..failure = const ServerUnreachableError();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [homeRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.listen(currentPlayerProfileProvider, (_, _) {});

    await expectLater(
      container.read(currentPlayerProfileProvider.future),
      throwsA(isA<ServerUnreachableError>()),
    );
  });
}
