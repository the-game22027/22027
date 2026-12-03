import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/shell/swipe_to_open_menu.dart';

Future<void> _pump(WidgetTester tester, TextDirection direction) =>
    tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: const Scaffold(
          endDrawer: Drawer(key: Key('menu')),
          body: SwipeToOpenMenu(child: SizedBox.expand()),
        ),
      ),
    );

void main() {
  testWidgets(
    'in Arabic the menu is on the left, so a swipe to the right opens it',
    (tester) async {
      await _pump(tester, TextDirection.rtl);
      await tester.dragFrom(const Offset(400, 300), const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('menu')), findsNothing);

      await tester.dragFrom(const Offset(400, 300), const Offset(200, 0));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('menu')), findsOneWidget);
    },
  );

  testWidgets(
    'in English the menu is on the right, so a swipe to the left opens it',
    (tester) async {
      await _pump(tester, TextDirection.ltr);
      await tester.dragFrom(const Offset(400, 300), const Offset(200, 0));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('menu')), findsNothing);

      await tester.dragFrom(const Offset(400, 300), const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('menu')), findsOneWidget);
    },
  );
}
