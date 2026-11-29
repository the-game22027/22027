import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shows [world] on a 390 × 844 phone at 2× pixels, the size of the preview artboards.
Future<void> pumpWorldOnPhone(WidgetTester tester, Widget world) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(textDirection: TextDirection.rtl, child: world),
  );
  await tester.pumpAndSettle();
}
