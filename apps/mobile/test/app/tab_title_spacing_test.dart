import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/app.dart';
import 'package:the_game/core/design/components/match_nav_bar.dart';
import 'package:the_game/core/design/components/tab_title.dart';

import '../helpers/fake_http_adapter.dart';
import '../helpers/in_memory_token_storage.dart';
import '../helpers/test_overrides.dart';

/// The title of every tab sits the same distance under the top bar (PO, 2026-12-05).
void main() {
  testWidgets('every tab puts its title at the same height', (tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    // The Squad's game scenes loop for ever; with motion off the test can settle.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: await createTestOverrides(
          savedLanguageCode: 'en',
          tokenStorage: InMemoryTokenStorage(testSession),
          httpClientAdapter: FakeHttpAdapter((_) => jsonResponse(meJson)),
        ),
        child: const TheGameApp(),
      ),
    );
    await tester.pumpAndSettle();

    final tops = <String, double>{};
    for (final tab in ['Matches', 'Ranking', 'Squad', 'Discover']) {
      await tester.tap(
        find
            .descendant(of: find.byType(MatchNavBar), matching: find.text(tab))
            .first,
      );
      await tester.pumpAndSettle();
      tops[tab] = tester.getTopLeft(find.byType(TabTitle).hitTestable()).dy;
    }

    expect(tops.values.toSet(), hasLength(1), reason: '$tops');
  });
}
