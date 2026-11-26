import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/presentation/view_models/google_sign_in_view_model.dart';
import 'package:the_game/features/account/presentation/view_models/profile_locale_sync.dart';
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

  group('profile language on sign-in (DEC-63)', () {
    test('a device with no saved language adopts the profile locale', () async {
      adapter = FakeHttpAdapter(
        (_) => jsonResponse(authTokensJson(locale: 'ar'), status: 201),
      );
      final container = await createContainer();

      await signInWithGoogle(container);

      expect(container.read(appLanguageControllerProvider), AppLanguage.arabic);
    });

    test('adopting the profile language does not send it back', () async {
      adapter = FakeHttpAdapter(
        (_) => jsonResponse(authTokensJson(locale: 'ar'), status: 201),
      );
      final container = await createContainer();
      container.listen(profileLocaleSyncProvider, (_, _) {});

      await signInWithGoogle(container);
      await pumpEventQueue();

      expect(adapter.sentRequests.map((request) => request.method), ['POST']);
    });

    test('a language the player already chose is kept', () async {
      adapter = FakeHttpAdapter(
        (_) => jsonResponse(authTokensJson(locale: 'ar'), status: 201),
      );
      final container = await createContainer(savedLanguageCode: 'en');

      await signInWithGoogle(container);

      expect(
        container.read(appLanguageControllerProvider),
        AppLanguage.english,
      );
    });

    test(
      'a new account keeps the app language and sends it to the profile',
      () async {
        // The server gives every new account the same default locale.
        adapter = FakeHttpAdapter(
          (request) => request.method == 'PATCH'
              ? jsonResponse({...meJson, 'locale': 'en'})
              : jsonResponse(
                  authTokensJson(locale: 'ar', isNewUser: true),
                  status: 201,
                ),
        );
        final container = await createContainer();

        await signInWithGoogle(container);

        expect(
          container.read(appLanguageControllerProvider),
          AppLanguage.english,
        );
        final patch = adapter.sentRequests.last;
        expect('${patch.method} ${patch.path}', 'PATCH /v1/me');
        expect(jsonDecode(patch.data as String), {'locale': 'en'});
      },
    );

    test(
      'a failed locale update still keeps the new account signed in',
      () async {
        adapter = FakeHttpAdapter(
          (request) => request.method == 'PATCH'
              ? problemResponse(503, 'SERVICE_UNAVAILABLE')
              : jsonResponse(
                  authTokensJson(locale: 'ar', isNewUser: true),
                  status: 201,
                ),
        );
        final container = await createContainer();

        final state = await signInWithGoogle(container);

        expect(state, isA<AsyncData<void>>());
        expect(container.read(sessionControllerProvider).value, isNotNull);
      },
    );
  });
}
