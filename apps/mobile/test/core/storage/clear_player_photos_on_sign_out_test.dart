import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/core/storage/clear_player_photos_on_sign_out.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fake_image_cache.dart';
import '../../helpers/test_overrides.dart';

void main() {
  test('ending the session deletes the cached player photos', () async {
    final container = await createSignedInTestContainer(
      FakeHttpAdapter((_) => jsonResponse(meJson)),
    );
    final photos = container.read(playerPhotoCacheProvider) as FakeImageCache;
    container.listen(clearPlayerPhotosOnSignOutProvider, (_, _) {});
    expect(photos.timesEmptied, 0);

    await container.read(sessionControllerProvider.notifier).endSession();
    await Future<void>.delayed(Duration.zero);

    expect(photos.timesEmptied, 1);
  });
}
