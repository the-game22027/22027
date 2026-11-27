import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/social_providers.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';
import '../support/social_test_fixtures.dart';

void main() {
  group('user directory', () {
    test('search sends the query and maps the users', () async {
      final adapter = FakeHttpAdapter(
        (_) => jsonResponse({
          'items': [userJson('u-4', username: 'carol')],
          'nextCursor': null,
        }),
      );
      final container = await createSignedInTestContainer(adapter);

      final page = await container
          .read(userDirectoryRepositoryProvider)
          .searchUsers('car');

      expect(page.items.single.username, 'carol');
      expect(adapter.sentRequests.single.queryParameters['query'], 'car');
    });

    test('a search the server rejects keeps the problem code', () async {
      final adapter = FakeHttpAdapter(
        (_) => problemResponse(400, 'VALIDATION_FAILED'),
      );
      final container = await createSignedInTestContainer(adapter);

      await expectLater(
        container.read(userDirectoryRepositoryProvider).searchUsers('c'),
        throwsA(
          isA<Object>().having(
            (error) => error.toString(),
            'text',
            contains('VALIDATION_FAILED'),
          ),
        ),
      );
    });

    test('profile maps the relationship and the pending request', () async {
      final adapter = FakeHttpAdapter(
        (_) => jsonResponse({
          ...userJson('u-5'),
          'relationship': 'REQUEST_RECEIVED',
          'requestId': 'req-5',
        }),
      );
      final container = await createSignedInTestContainer(adapter);

      final profile = await container
          .read(userDirectoryRepositoryProvider)
          .fetchUserProfile('u-5');

      expect(profile.relationship, UserRelationship.requestReceived);
      expect(profile.requestId, 'req-5');
    });

    test('a blocked or unknown profile is USER_NOT_FOUND', () async {
      final adapter = FakeHttpAdapter(
        (_) => problemResponse(404, 'USER_NOT_FOUND'),
      );
      final container = await createSignedInTestContainer(adapter);

      await expectLater(
        container.read(userDirectoryRepositoryProvider).fetchUserProfile('x'),
        failsWith(SocialFailureReason.userNotFound),
      );
    });
  });
}
