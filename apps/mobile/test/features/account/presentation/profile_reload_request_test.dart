import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/session/player_profile_reload_request.dart';
import 'package:the_game/features/account/presentation/view_models/profile_view_model.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';

void main() {
  test(
    'a profile that failed offline loads on the next pull to refresh',
    () async {
      var isOnline = false;
      final container = await createSignedInTestContainer(
        FakeHttpAdapter((request) {
          if (isOnline) return jsonResponse(meJson);
          throw DioException.connectionError(
            requestOptions: request,
            reason: 'offline',
          );
        }),
      );
      container.listen(profileViewModelProvider, (_, _) {});

      // The app retries a failed load three times, then shows the error.
      await expectLater(
        container.read(profileViewModelProvider.future),
        throwsA(anything),
      );
      expect(container.read(profileViewModelProvider).value, isNull);

      isOnline = true;
      container
          .read(playerProfileReloadRequestProvider.notifier)
          .requestReload();
      final profile = await container.read(profileViewModelProvider.future);

      expect(profile.displayName, isNotEmpty);
      expect(container.read(profileViewModelProvider).value, isNotNull);
    },
  );
}
