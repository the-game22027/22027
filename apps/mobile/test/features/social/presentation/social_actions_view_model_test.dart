import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/social_actions_view_model.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';
import '../support/social_test_fixtures.dart';

void main() {
  test('a retry through SocialActionsViewModel sends the given key', () async {
    final adapter = FakeHttpAdapter(
      (_) => jsonResponse(requestJson(), status: 201),
    );
    final container = await createSignedInTestContainer(adapter);
    final actions = container.read(socialActionsViewModelProvider.notifier);

    await actions.sendFriendRequest('u-2', idempotencyKey: 'key-1');
    await actions.sendFriendRequest('u-2', idempotencyKey: 'key-1');

    expect(adapter.sentRequests.map((r) => r.headers['Idempotency-Key']), [
      'key-1',
      'key-1',
    ]);
    expect(container.read(socialActionsViewModelProvider), isFalse);
  });

  test('accepting refreshes the sender profile', () async {
    final adapter = FakeHttpAdapter(
      (request) => request.method == 'POST'
          ? jsonResponse(requestJson(status: 'ACCEPTED'))
          : jsonResponse({
              ...userJson('u-1'),
              'relationship': 'REQUEST_RECEIVED',
              'requestId': 'req-1',
            }),
    );
    final container = await createSignedInTestContainer(adapter);
    container.listen(userProfileProvider('u-1'), (_, _) {});
    await container.read(userProfileProvider('u-1').future);
    adapter.sentRequests.clear();

    await container
        .read(socialActionsViewModelProvider.notifier)
        .acceptFriendRequest('req-1');
    await container.read(userProfileProvider('u-1').future);

    expect(adapter.sentRequests.map((r) => '${r.method} ${r.path}'), [
      'POST /v1/friend-requests/req-1/accept',
      'GET /v1/users/u-1',
    ]);
  });

  test('removing a friend refreshes the list', () async {
    final adapter = FakeHttpAdapter(
      (request) => request.method == 'DELETE'
          ? ResponseBody.fromString('', 204)
          : jsonResponse(connectedPage()),
    );
    final container = await createSignedInTestContainer(adapter);
    container.listen(friendsProvider, (_, _) {});
    await container.read(friendsProvider.future);

    await container
        .read(socialActionsViewModelProvider.notifier)
        .removeFriend('u-3');
    await container.read(friendsProvider.future);

    expect(adapter.sentRequests.map((r) => r.method), ['GET', 'DELETE', 'GET']);
    expect(adapter.sentRequests[1].path, '/v1/me/friends/u-3');
  });

  test('blocking refreshes lists and the profile', () async {
    final adapter = FakeHttpAdapter(
      (request) => switch (request.method) {
        'PUT' => ResponseBody.fromString('', 204),
        _ when request.path == '/v1/users/u-3' => jsonResponse({
          ...userJson('u-3'),
          'relationship': 'FRIENDS',
          'requestId': null,
        }),
        _ => jsonResponse(connectedPage()),
      },
    );
    final container = await createSignedInTestContainer(adapter);
    container
      ..listen(blockedUsersProvider, (_, _) {})
      ..listen(friendsProvider, (_, _) {})
      ..listen(userProfileProvider('u-3'), (_, _) {});
    await container.read(blockedUsersProvider.future);
    await container.read(friendsProvider.future);
    await container.read(userProfileProvider('u-3').future);
    adapter.sentRequests.clear();

    await container
        .read(socialActionsViewModelProvider.notifier)
        .blockUser('u-3');
    await container.read(blockedUsersProvider.future);
    await container.read(friendsProvider.future);
    await container.read(userProfileProvider('u-3').future);

    expect(
      adapter.sentRequests.map((r) => '${r.method} ${r.path}'),
      unorderedEquals([
        'PUT /v1/me/blocks/u-3',
        'GET /v1/me/blocks',
        'GET /v1/me/friends',
        'GET /v1/users/u-3',
      ]),
    );
    expect(adapter.sentRequests.first.method, 'PUT');
  });

  test('a refused block keeps the lists and clears busy state', () async {
    final adapter = FakeHttpAdapter(
      (request) => request.method == 'PUT'
          ? problemResponse(404, 'USER_NOT_FOUND')
          : jsonResponse(connectedPage()),
    );
    final container = await createSignedInTestContainer(adapter);
    container.listen(blockedUsersProvider, (_, _) {});
    await container.read(blockedUsersProvider.future);
    adapter.sentRequests.clear();

    await expectLater(
      container.read(socialActionsViewModelProvider.notifier).blockUser('u-9'),
      failsWith(SocialFailureReason.userNotFound),
    );
    await container.read(blockedUsersProvider.future);

    expect(adapter.sentRequests.map((r) => r.method), ['PUT']);
    expect(container.read(socialActionsViewModelProvider), isFalse);
  });
}
