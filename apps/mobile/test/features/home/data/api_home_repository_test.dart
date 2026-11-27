import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/home/domain/models/player_profile.dart';
import 'package:the_game/features/home/home_providers.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';

void main() {
  test('maps GET /v1/me into PlayerProfile', () async {
    final adapter = FakeHttpAdapter((_) => jsonResponse(meJson));
    final container = await createSignedInTestContainer(adapter);

    final profile = await container
        .read(homeRepositoryProvider)
        .fetchCurrentPlayerProfile();

    expect(profile, const PlayerProfile(displayName: 'Alice', locale: 'en'));
    expect(adapter.sentRequests.single.path, '/v1/me');
  });

  test('surfaces server errors as ApiProblemError', () async {
    final adapter = FakeHttpAdapter((_) => problemResponse(500, 'INTERNAL'));
    final container = await createSignedInTestContainer(adapter);

    await expectLater(
      container.read(homeRepositoryProvider).fetchCurrentPlayerProfile(),
      throwsA(isA<ApiProblemError>()),
    );
  });
}
