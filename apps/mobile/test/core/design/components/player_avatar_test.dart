import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/storage/media_cache.dart';

Future<void> pumpAvatar(WidgetTester tester, {String? avatarUrl}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: buildNightMatchTheme(),
        home: Scaffold(
          body: PlayerAvatar(
            initials: 'م ص',
            avatarUrl: avatarUrl,
            size: 56,
            isMe: true,
          ),
        ),
      ),
    );

void main() {
  testWidgets('without an avatarUrl it renders initials without network load', (
    tester,
  ) async {
    await pumpAvatar(tester);

    expect(find.text('م ص'), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('rejects non-https avatarUrl and renders initials only', (
    tester,
  ) async {
    await pumpAvatar(tester, avatarUrl: 'http://tracker.example/x.png');

    expect(find.text('م ص'), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('an https avatarUrl goes through the avatar disk cache', (
    tester,
  ) async {
    await pumpAvatar(
      tester,
      avatarUrl: 'https://lh3.googleusercontent.com/a/sample',
    );

    final cached = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(cached.cacheManager, same(MediaCache.avatars));
    expect(cached.memCacheHeight, isNull);
    // The initials stand in while it loads.
    expect(find.text('م ص'), findsOneWidget);
  });
}
