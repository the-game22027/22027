import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/network_crest.dart';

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
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a PNG URL loads an image and keeps the code while it loads', (
    tester,
  ) async {
    await pumpCrest(tester, 'https://crests.example/64.png');

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('LIV'), findsOneWidget);
  });

  testWidgets('a failed image falls back to the code', (tester) async {
    await pumpCrest(tester, 'https://crests.example/64.png');
    await tester.pumpAndSettle();

    expect(find.text('LIV'), findsOneWidget);
  });
}
