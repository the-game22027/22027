import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/domain/repositories/profile_repository.dart';
import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/in_memory_token_storage.dart';
import '../../../helpers/test_overrides.dart';

void main() {
  Map<String, Object?> readJsonBody(RequestOptions request) =>
      jsonDecode(request.data as String) as Map<String, Object?>;

  Future<ProviderContainer> createContainer(
    FakeHttpAdapter adapter, {
    bool isSignedIn = true,
  }) async {
    final container = ProviderContainer(
      overrides: await createTestOverrides(
        tokenStorage: InMemoryTokenStorage(isSignedIn ? testSession : null),
        httpClientAdapter: adapter,
        savedLanguageCode: 'en',
      ),
    );
    addTearDown(container.dispose);
    await container.read(sessionControllerProvider.future);
    return container;
  }

  group('PATCH /v1/me body', () {
    late FakeHttpAdapter adapter;
    late ProfileRepository repository;

    setUp(() async {
      adapter = FakeHttpAdapter((_) => jsonResponse(meJson));
      repository = (await createContainer(
        adapter,
      )).read(profileRepositoryProvider);
    });

    test('sends only the changed fields', () async {
      await repository.updatePlayerAccountProfile(
        const ProfileChanges(displayName: 'Alice B'),
      );

      expect(readJsonBody(adapter.sentRequests.single), {
        'displayName': 'Alice B',
      });
    });

    test('removing the username sends an explicit null', () async {
      await repository.updatePlayerAccountProfile(
        const ProfileChanges(removeUsername: true),
      );

      final body = readJsonBody(adapter.sentRequests.single);
      expect(body, {'username': null});
    });

    test('sends the locale as its code', () async {
      await repository.updatePlayerAccountProfile(
        const ProfileChanges(locale: 'ar'),
      );

      expect(readJsonBody(adapter.sentRequests.single), {'locale': 'ar'});
    });

    test('sets avatar and favourite team, or clears them with nulls', () async {
      await repository.updatePlayerAccountProfile(
        const ProfileChanges(
          avatarUrl: 'https://example.test/a.png',
          favouriteTeamId: 'team-1',
        ),
      );
      await repository.updatePlayerAccountProfile(
        const ProfileChanges(removeAvatar: true, removeFavouriteTeam: true),
      );

      expect(readJsonBody(adapter.sentRequests.first), {
        'avatarUrl': 'https://example.test/a.png',
        'favouriteTeamId': 'team-1',
      });
      expect(readJsonBody(adapter.sentRequests.last), {
        'avatarUrl': null,
        'favouriteTeamId': null,
      });
    });

    test(
      'reads identities and privacy, tolerating unknown providers',
      () async {
        adapter = FakeHttpAdapter(
          (_) => jsonResponse({
            ...meJson,
            'favouriteTeamId': 'team-1',
            'identities': [
              {
                'id': 'i-1',
                'provider': 'GOOGLE',
                'label': 'alice@example.test',
              },
              {'id': 'i-2', 'provider': 'APPLE', 'label': 'alice'},
            ],
            'privacy': {'predictionVisibility': 'FRIENDS_AFTER_KICKOFF'},
          }),
        );
        repository = (await createContainer(
          adapter,
        )).read(profileRepositoryProvider);

        final profile = await repository.fetchPlayerAccountProfile();

        expect(profile.favouriteTeamId, 'team-1');
        expect(profile.linkedIdentities.map((identity) => identity.provider), [
          SignInProvider.google,
          SignInProvider.unknown,
        ]);
        expect(profile.predictionVisibility, 'FRIENDS_AFTER_KICKOFF');
      },
    );
  });
}
