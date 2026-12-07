import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/components/player_avatar.dart';

import '../../../helpers/component_golden.dart';
import '../../../helpers/fake_image_cache.dart';
import '../../../helpers/sample_photo.dart';

void main() {
  testWidgets('loaded photos and crests are never stretched; a failed one '
      'shows initials', (tester) async {
    final photos = FakeImageCache(bytes: await createWidePhotoBytes(tester));
    await pumpComponentsOnPhone(tester, [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          PlayerAvatar(
            initials: 'م ص',
            avatarUrl: 'https://photos.example/loaded.png',
            cacheManager: photos,
            size: 96,
            isOnline: true,
          ),
          NetworkCrest(
            code: 'LIV',
            imageUrl: 'https://crests.example/loaded.png',
            cacheManager: photos,
            size: 96,
          ),
          PlayerAvatar(
            initials: 'ك س',
            avatarUrl: 'https://photos.example/missing.png',
            cacheManager: FakeImageCache(),
            size: 96,
          ),
        ],
      ),
    ], height: 160);
    await waitForImages(tester);

    expect(find.text('م ص'), findsNothing);
    expect(find.text('LIV'), findsNothing);
    expect(find.text('ك س'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/remote_photos.png'),
    );
  });
}
