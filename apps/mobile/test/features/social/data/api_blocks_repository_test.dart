import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/social_providers.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';
import '../support/social_test_fixtures.dart';

void main() {
  group('blocks', () {
    test('block, unblock and list', () async {
      final adapter = FakeHttpAdapter(
        (request) => request.method == 'GET'
            ? jsonResponse(connectedPage())
            : ResponseBody.fromString('', 204),
      );
      final container = await createSignedInTestContainer(adapter);
      final repository = container.read(blocksRepositoryProvider);

      await repository.blockUser('u-3');
      await repository.unblockUser('u-3');
      final page = await repository.listBlockedUsers();

      expect(adapter.sentRequests.map((r) => '${r.method} ${r.path}'), [
        'PUT /v1/me/blocks/u-3',
        'DELETE /v1/me/blocks/u-3',
        'GET /v1/me/blocks',
      ]);
      expect(page.items.single.user.id, 'u-3');
    });

    test('blocking yourself is a typed failure', () async {
      final adapter = FakeHttpAdapter(
        (_) => problemResponse(422, 'CANNOT_TARGET_YOURSELF'),
      );
      final container = await createSignedInTestContainer(adapter);

      await expectLater(
        container.read(blocksRepositoryProvider).blockUser('me'),
        failsWith(SocialFailureReason.cannotTargetYourself),
      );
    });
  });
}
