import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/storage/media_cache.dart';

Future<void> pumpCrest(WidgetTester tester, String? imageUrl) =>
    tester.pumpWidget(
      MaterialApp(
        theme: buildNightMatchTheme(),
        home: Scaffold(
          body: NetworkCrest(code: 'LIV', imageUrl: imageUrl, size: 48),
        ),
      ),
    );

void main() {
  testWidgets('without a URL the code shows on a disc', (tester) async {
    await pumpCrest(tester, null);

    expect(find.text('LIV'), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('a non-https URL falls back to the code without network fetch', (
    tester,
  ) async {
    await pumpCrest(tester, 'http://insecure.example/64.png');

    expect(find.text('LIV'), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets(
    'a PNG URL loads through the crest disk cache and shows code while loading',
    (tester) async {
      await pumpCrest(tester, 'https://crests.example/64.png');

      final cached = tester.widget<CachedNetworkImage>(
        find.byType(CachedNetworkImage),
      );
      expect(cached.cacheManager, same(MediaCache.crests));
      expect(find.text('LIV'), findsOneWidget);
    },
  );
}
