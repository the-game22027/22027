import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/app.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/presentation/views/account_screen.dart';
import 'package:the_game/features/account/presentation/views/sign_in_screen.dart';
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

  testWidgets(
    'deleting from the account screen lands on sign-in with a notice',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: await createOverrides(),
          child: const TheGameApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open-account')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-account')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-delete-account')));
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsOneWidget);
      expect(find.byKey(const Key('account-deletion-notice')), findsOneWidget);
    },
  );

  for (final (closeDialog, how) in [
    ((WidgetTester tester) => tester.tapAt(const Offset(4, 4)), 'outside'),
    (
      (WidgetTester tester) =>
          tester.tap(find.byKey(const Key('reauthenticate-dev-submit'))),
      'after typing another subject',
    ),
  ]) {
    testWidgets(
      'closing the dev re-authentication dialog $how does not crash',
      (tester) async {
        server
          ..requiresRecentSignIn = true
          ..reauthenticatedUserId = 'someone-else';
        await tester.pumpWidget(
          ProviderScope(
            overrides: await createOverrides(),
            child: const TheGameApp(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('open-account')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('delete-account')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-delete-account')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('reauthenticate-with-dev-account')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('reauthenticate-dev-subject')),
          'bob',
        );

        await closeDialog(tester);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(AccountScreen), findsOneWidget);
        // Only the first, refused attempt: nothing was deleted.
        expect(
          server.receivedRequests.where(
            (request) => request == 'DELETE /v1/me',
          ),
          hasLength(1),
        );
      },
    );
  }
}
