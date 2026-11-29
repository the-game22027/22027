import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/account/presentation/view_models/profile_locale_sync.dart';
import 'package:the_game/features/home/presentation/view_models/home_view_model.dart';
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

  group('app language follows to the profile (DEC-63)', () {
    Future<void> changeLanguageToArabic(ProviderContainer container) async {
      container.listen(profileLocaleSyncProvider, (_, _) {});
      await container
          .read(appLanguageControllerProvider.notifier)
          .changeLanguage(AppLanguage.arabic);
      await pumpEventQueue();
    }

    test('a signed-in language change sends PATCH /v1/me {locale}', () async {
      final adapter = FakeHttpAdapter((_) => jsonResponse(meJson));
      final container = await createContainer(adapter);

      await changeLanguageToArabic(container);

      final request = adapter.sentRequests.single;
      expect(request.method, 'PATCH');
      expect(readJsonBody(request), {'locale': 'ar'});
    });

    test('a failed PATCH keeps the local choice', () async {
      final adapter = FakeHttpAdapter(
        (request) => throw DioException.connectionError(
          requestOptions: request,
          reason: 'offline',
        ),
      );
      final container = await createContainer(adapter);

      await changeLanguageToArabic(container);

      expect(container.read(appLanguageControllerProvider), AppLanguage.arabic);
    });

    test(
      'a saved language change refetches the profile shown on home',
      () async {
        final adapter = FakeHttpAdapter((_) => jsonResponse(meJson));
        final container = await createContainer(adapter);
        container.listen(currentPlayerProfileProvider, (_, _) {});
        await container.read(currentPlayerProfileProvider.future);

        await changeLanguageToArabic(container);

        expect(adapter.sentRequests.map((request) => request.method), [
          'GET',
          'PATCH',
          'GET',
        ]);
      },
    );

    test('a signed-out language change sends nothing', () async {
      final adapter = FakeHttpAdapter((_) => jsonResponse(meJson));
      final container = await createContainer(adapter, isSignedIn: false);

      await changeLanguageToArabic(container);

      expect(adapter.sentRequests, isEmpty);
    });
  });
}
