import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/account_deletion_outcome.dart';
import 'package:the_game/features/account/presentation/view_models/account_deletion_notice.dart';
import 'package:the_game/features/account/presentation/view_models/account_view_model.dart';
import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/in_memory_token_storage.dart';
import '../../../helpers/test_overrides.dart';
import '../support/fake_deletion_server.dart';

void main() {
  late InMemoryTokenStorage storage;
  late FakeDeletionServer server;

  setUp(() {
    storage = InMemoryTokenStorage(testSession);
    server = FakeDeletionServer(requiresRecentSignIn: false);
  });

  Future<List<Override>> createOverrides() async => [
    ...await createTestOverrides(
      tokenStorage: storage,
      httpClientAdapter: FakeHttpAdapter(server.answerRequest),
    ),
    googleIdentityGatewayProvider.overrideWithValue(CancellingGoogleGateway()),
  ];

  Future<ProviderContainer> createContainer() async {
    final container = ProviderContainer(overrides: await createOverrides());
    addTearDown(container.dispose);
    await container.read(sessionControllerProvider.future);
    return container;
  }

  test('202 signs out locally and shows the notice', () async {
    final container = await createContainer();

    container.listen(accountViewModelProvider, (_, _) {});

    final outcome = await container
        .read(accountViewModelProvider.notifier)
        .deleteAccount(askHowToReauthenticate: () async => null);

    expect(outcome, isA<AccountDeletionRequested>());
    expect(storage.session, isNull);
    expect(container.read(accountDeletionNoticeProvider), isTrue);
  });

  test(
    'an old sign-in asks for re-authentication and keeps the session',
    () async {
      server.requiresRecentSignIn = true;
      final container = await createContainer();

      final outcome = await container
          .read(requestAccountDeletionProvider)
          .call();

      expect(outcome, isA<ReauthenticationRequired>());
      expect(storage.session, isNotNull);
    },
  );

  test('re-authenticating as the same player retries and deletes', () async {
    server.requiresRecentSignIn = true;
    final container = await createContainer();

    final outcome = await container
        .read(requestAccountDeletionProvider)
        .afterDevSignIn('alice');

    expect(outcome, isA<AccountDeletionRequested>());
    expect(server.receivedRequests.last, 'DELETE /v1/me');
    expect(storage.session, isNull);
  });

  test('re-authenticating as another player deletes nothing', () async {
    server
      ..requiresRecentSignIn = true
      ..reauthenticatedUserId = 'someone-else';
    final container = await createContainer();

    final outcome = await container
        .read(requestAccountDeletionProvider)
        .afterDevSignIn('bob');

    expect(outcome, isA<ReauthenticatedAsDifferentAccount>());
    expect(server.receivedRequests, isNot(contains('DELETE /v1/me')));
    // The other account's new session is revoked with its own token, not ours.
    expect(server.logoutAuthorizationHeaders, ['Bearer fresh-access']);
    expect(storage.session?.accessToken, testSession.accessToken);
  });

  test('cancelling the Google re-authentication changes nothing', () async {
    server.requiresRecentSignIn = true;
    final container = await createContainer();

    final outcome = await container
        .read(requestAccountDeletionProvider)
        .afterGoogleSignIn();

    expect(outcome, isA<ReauthenticationCancelled>());
    expect(server.receivedRequests, ['GET /v1/me']);
    expect(storage.session, isNotNull);
  });
}
