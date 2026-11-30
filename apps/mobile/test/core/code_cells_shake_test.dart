import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/code_cells.dart';

void main() {
  testWidgets(
    'a refused code shakes the cells once, and a code that is not refused does not',
    (tester) async {
      var buzzes = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'HapticFeedback.vibrate') buzzes++;
            return null;
          });
      final controller = TextEditingController(text: 'K7M2QX');
      addTearDown(controller.dispose);
      Widget cells({required bool hasError}) => MaterialApp(
        theme: buildNightMatchTheme(),
        home: Scaffold(
          body: CodeCells(
            controller: controller,
            allowedCharacters: RegExp('[A-Z0-9]'),
            hasError: hasError,
            autofocus: false,
          ),
        ),
      );
      double offsetOfCells() => tester
          .widget<Transform>(
            find
                .descendant(
                  of: find.byType(CodeCells),
                  matching: find.byType(Transform),
                )
                .first,
          )
          .transform
          .getTranslation()
          .x;

      await tester.pumpWidget(cells(hasError: false));
      expect(offsetOfCells(), 0);

      await tester.pumpWidget(cells(hasError: true));
      await tester.pump(const Duration(milliseconds: 60));
      expect(offsetOfCells().abs(), greaterThan(1));
      expect(buzzes, 1);

      await tester.pump(const Duration(milliseconds: 600));
      expect(offsetOfCells(), 0);
      // Still refused on the next rebuild: no second shake.
      await tester.pumpWidget(cells(hasError: true));
      expect(buzzes, 1);
    },
  );
}
