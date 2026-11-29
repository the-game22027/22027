import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/presentation/view_models/google_sign_in_view_model.dart';
import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';
import '../support/fake_google_identity_gateway.dart';

void main() {
  late FakeHttpAdapter adapter;
  late FakeGoogleIdentityGateway gateway;

  setUp(() {
    adapter = FakeHttpAdapter(
      (_) => jsonResponse(authTokensJson(), status: 201),
    );
    gateway = FakeGoogleIdentityGateway(
      const GoogleIdTokenReceived('google-id-token'),
    );
  });

  Future<ProviderContainer> createContainer({String? savedLanguageCode}) async {
    final container = ProviderContainer(
      overrides: [
        ...await createTestOverrides(
          config: configuredDevConfig,
          httpClientAdapter: adapter,
          savedLanguageCode: savedLanguageCode,
        ),
        googleIdentityGatewayProvider.overrideWithValue(gateway),
      ],
    );
    addTearDown(container.dispose);
    await container.read(sessionControllerProvider.future);
    // Keep the auto-dispose controller alive between the calls of a test.
    container.listen(googleSignInViewModelProvider, (_, _) {});
    return container;
  }

  Future<AsyncValue<void>> signInWithGoogle(ProviderContainer container) async {
    await container
        .read(googleSignInViewModelProvider.notifier)
        .signInWithGoogle();
    return container.read(googleSignInViewModelProvider);
  }

  test(
    'a Google ID token is sent to the backend and starts a session',
    () async {
      final container = await createContainer();

      final state = await signInWithGoogle(container);

      expect(state, isA<AsyncData<void>>());
      final request = adapter.sentRequests.single;
      expect(request.path, '/v1/auth/google');
      expect(
        (jsonDecode(request.data as String) as Map)['idToken'],
        'google-id-token',
      );
      expect(
        container.read(sessionControllerProvider).value?.accessToken,
        'google-access',
      );
    },
  );

  test(
    'cancelling the account picker is not an error and calls nothing',
    () async {
      gateway.result = const GoogleSignInCancelled();
      final container = await createContainer();

      final state = await signInWithGoogle(container);

      expect(state, isA<AsyncData<void>>());
      expect(adapter.sentRequests, isEmpty);
      expect(container.read(sessionControllerProvider).value, isNull);
    },
  );

  test('Google being unavailable on the device is a typed error', () async {
    gateway.result = const GoogleSignInUnavailable('uiUnavailable');
    final container = await createContainer();

    final state = await signInWithGoogle(container);

    expect(state.error, isA<GoogleSignInUnavailableError>());
  });

  test(
    'a token the backend rejects or a disabled account surfaces its code',
    () async {
      for (final (status, code) in [
        (401, 'PROVIDER_TOKEN_INVALID'),
        (403, 'ACCOUNT_DISABLED'),
      ]) {
        adapter = FakeHttpAdapter((_) => problemResponse(status, code));
        final container = await createContainer();

        final state = await signInWithGoogle(container);

        expect(
          state.error,
          isA<ApiProblemError>().having((e) => e.problem.code, 'code', code),
        );
        expect(container.read(sessionControllerProvider).value, isNull);
      }
    },
  );
}
