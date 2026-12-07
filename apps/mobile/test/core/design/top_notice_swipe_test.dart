import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/top_notice.dart';

void main() {
  for (final direction in [const Offset(400, 0), const Offset(-400, 0)]) {
    testWidgets('a swipe to ${direction.dx > 0 ? 'the right' : 'the left'} '
        'closes the notice', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNightMatchTheme(),
          home: Scaffold(
            body: Builder(
              builder: (c) {
                context = c;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      TopNotice.show(context, 'Saved');
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(TopNotice.cardKey), findsOneWidget);

      await tester.fling(find.byKey(TopNotice.cardKey), direction, 1000);
      await tester.pumpAndSettle();

      expect(find.byKey(TopNotice.cardKey), findsNothing);
    });
  }
}
