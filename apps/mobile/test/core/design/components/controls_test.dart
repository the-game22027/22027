import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/components/code_cells.dart';
import 'package:the_game/core/design/components/match_switch.dart';
import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/components/segmented_tabs.dart';

import '../../../helpers/component_golden.dart';

final _roomCode = RegExp('[23456789ABCDEFGHJKMNPQRSTUVWXYZ]');

void main() {
  testWidgets('header, tabs, switches and code cells match the artboards', (
    tester,
  ) async {
    await pumpComponentsOnPhone(tester, [
      ScreenHeader(
        title: 'أوضة صحاب',
        onBack: () {},
        action: const Text('اقفل الأوضة'),
      ),
      SegmentedTabs(
        options: const [(0, 'صحابي'), (1, 'الدوريات')],
        selected: 0,
        onSelected: (_) {},
      ),
      Row(
        children: [
          MatchSwitch(value: true, onChanged: (_) {}, semanticLabel: 'on'),
          const SizedBox(width: 16),
          MatchSwitch(value: false, onChanged: (_) {}, semanticLabel: 'off'),
        ],
      ),
      CodeCells(
        controller: TextEditingController(text: 'K7M'),
        allowedCharacters: _roomCode,
        autofocus: false,
      ),
      CodeCells(
        controller: TextEditingController(text: 'K7M2QZ'),
        allowedCharacters: _roomCode,
        hasError: true,
        autofocus: false,
      ),
    ]);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/controls_ar.png'),
    );
  });

  testWidgets('a tab tap reports its value', (tester) async {
    int? picked;
    await pumpComponentsOnPhone(tester, [
      SegmentedTabs(
        options: const [(0, 'week'), (1, 'month')],
        selected: 0,
        onSelected: (value) => picked = value,
      ),
    ]);
    await tester.tap(find.text('month'));
    expect(picked, 1);
  });

  testWidgets('a switch tap asks for the other value', (tester) async {
    bool? asked;
    await pumpComponentsOnPhone(tester, [
      MatchSwitch(
        value: true,
        onChanged: (value) => asked = value,
        semanticLabel: 'x',
      ),
    ]);
    await tester.tap(find.byType(MatchSwitch));
    expect(asked, isFalse);
  });

  testWidgets(
    'code cells keep only allowed characters, in upper case, and report a full code',
    (tester) async {
      final controller = TextEditingController();
      String? completed;
      await pumpComponentsOnPhone(tester, [
        CodeCells(
          controller: controller,
          allowedCharacters: _roomCode,
          autofocus: false,
          onCompleted: (code) => completed = code,
        ),
      ]);
      await tester.enterText(find.byType(TextField), 'k7m 0q2x');
      expect(controller.text, 'K7MQ2X');
      expect(completed, 'K7MQ2X');
    },
  );
}
