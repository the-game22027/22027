import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/social_providers.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';
import '../support/social_test_fixtures.dart';

void main() {
  group('friend requests', () {
    test('sending posts the user id with an Idempotency-Key', () async {
      final adapter = FakeHttpAdapter(
        (_) => jsonResponse(requestJson(), status: 201),
      );
      final container = await createSignedInTestContainer(adapter);

      final request = await container
          .read(friendsRepositoryProvider)
          .sendFriendRequest('u-2');

      expect(request.status, FriendRequestStatus.pending);
      expect(request.to.username, 'bob');
      expect(request.createdAt, DateTime.utc(2026, 11, 17, 10));
      final sent = adapter.sentRequests.single;
      expect(sent.method, 'POST');
      expect(sent.path, '/v1/friend-requests');
      expect(jsonDecode(sent.data as String), {'userId': 'u-2'});
      expect(sent.headers['Idempotency-Key'], isNotEmpty);
    });

    test('a request that exists keeps the existing request id', () async {
      final adapter = FakeHttpAdapter(
        (_) => jsonResponse(
          {
            'status': 409,
            'code': 'FRIEND_REQUEST_EXISTS',
            'requestId': 'req-9',
          },
          status: 409,
          contentType: 'application/problem+json',
        ),
      );
      final container = await createSignedInTestContainer(adapter);

      await expectLater(
        container.read(friendsRepositoryProvider).sendFriendRequest('u-2'),
        throwsA(
          isA<KnownProblemError<SocialFailureReason>>()
              .having(
                (e) => e.reason,
                'reason',
                SocialFailureReason.friendRequestExists,
              )
              .having((e) => e.problem.requestId, 'requestId', 'req-9'),
        ),
      );
    });

    test('listing asks for the direction and maps the page', () async {
      final adapter = FakeHttpAdapter(
        (_) => jsonResponse({
          'items': [requestJson()],
          'nextCursor': null,
        }),
      );
      final container = await createSignedInTestContainer(adapter);

      final page = await container
          .read(friendsRepositoryProvider)
          .listFriendRequests(FriendRequestDirection.incoming, cursor: 'c1');

      expect(page.items.single.id, 'req-1');
      expect(page.hasMorePages, isFalse);
      final query = adapter.sentRequests.single.queryParameters;
      expect(query['direction'], 'incoming');
      expect(query['cursor'], 'c1');
    });

    test('accept and decline return the updated request', () async {
      final adapter = FakeHttpAdapter(
        (request) => jsonResponse(
          requestJson(
            status: request.path.endsWith('accept') ? 'ACCEPTED' : 'DECLINED',
          ),
        ),
      );
      final container = await createSignedInTestContainer(adapter);
      final repository = container.read(friendsRepositoryProvider);

      expect(
        (await repository.acceptFriendRequest('req-1')).status,
        FriendRequestStatus.accepted,
      );
      expect(
        (await repository.declineFriendRequest('req-1')).status,
        FriendRequestStatus.declined,
      );
      expect(adapter.sentRequests.map((r) => r.path), [
        '/v1/friend-requests/req-1/accept',
        '/v1/friend-requests/req-1/decline',
      ]);
    });

    test(
      'accepting a request that is not pending is a typed failure',
      () async {
        final adapter = FakeHttpAdapter(
          (_) => problemResponse(409, 'FRIEND_REQUEST_NOT_PENDING'),
        );
        final container = await createSignedInTestContainer(adapter);

        await expectLater(
          container
              .read(friendsRepositoryProvider)
              .acceptFriendRequest('req-1'),
          failsWith(SocialFailureReason.friendRequestNotPending),
        );
      },
    );

    test('cancelling sends DELETE; an unknown request is typed', () async {
      var answerWithProblem = false;
      final adapter = FakeHttpAdapter(
        (_) => answerWithProblem
            ? problemResponse(404, 'FRIEND_REQUEST_NOT_FOUND')
            : ResponseBody.fromString('', 204),
      );
      final container = await createSignedInTestContainer(adapter);
      final repository = container.read(friendsRepositoryProvider);

      await repository.cancelFriendRequest('req-1');
      expect(adapter.sentRequests.single.method, 'DELETE');

      answerWithProblem = true;
      await expectLater(
        repository.cancelFriendRequest('req-1'),
        failsWith(SocialFailureReason.friendRequestNotFound),
      );
    });
  });

  group('friends', () {
    test('listing maps friends and the cursor', () async {
      final adapter = FakeHttpAdapter((_) => jsonResponse(connectedPage()));
      final container = await createSignedInTestContainer(adapter);

      final page = await container.read(friendsProvider.future);

      expect(page.items.single.user.id, 'u-3');
      expect(page.items.single.since, DateTime.utc(2026, 11, 1, 8));
      expect(page.nextCursor, 'next-1');
      expect(adapter.sentRequests.single.path, '/v1/me/friends');
    });

    test(
      'a server failure on remove passes through as ApiProblemError',
      () async {
        final adapter = FakeHttpAdapter(
          (_) => problemResponse(500, 'INTERNAL'),
        );
        final container = await createSignedInTestContainer(adapter);

        await expectLater(
          container.read(friendsRepositoryProvider).removeFriend('u-3'),
          throwsA(
            isA<ApiProblemError>().having(
              (error) => error.problem.code,
              'code',
              'INTERNAL',
            ),
          ),
        );
      },
    );
  });
}
