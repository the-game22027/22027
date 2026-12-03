import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/components/pressable_box.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';

final _decoration = BoxDecoration(
  color: const Color(0xFF123456),
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: const Color(0xFFFFFFFF), width: 3),
);

Future<Offset> _childCorner(WidgetTester tester, Widget box) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(alignment: Alignment.topLeft, child: box),
      ),
    ),
  );
  return tester.getTopLeft(find.byKey(const Key('inside')));
}

void main() {
  const inside = SizedBox(key: Key('inside'), width: 20, height: 20);

  testWidgets('puts its child where a Container with the same arguments does', (
    tester,
  ) async {
    const padding = EdgeInsetsDirectional.symmetric(
      horizontal: 14,
      vertical: 8,
    );
    final fromContainer = await _childCorner(
      tester,
      Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: padding,
        decoration: _decoration,
        child: inside,
      ),
    );
    final fromBox = await _childCorner(
      tester,
      PressableBox(
        onTap: () {},
        constraints: const BoxConstraints(minHeight: 60),
        padding: padding,
        decoration: _decoration,
        child: inside,
      ),
    );
    expect(fromBox, fromContainer);
  });

  testWidgets('answers a tap and keeps its ripple above the fill', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PressableBox(
              onTap: () => taps++,
              decoration: _decoration,
              child: inside,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('inside')));
    expect(taps, 1);
    // The Material that paints the ripple is inside the decorated box, so the fill cannot hide it.
    expect(
      find.descendant(
        of: find.byType(DecoratedBox).first,
        matching: find.byType(InkWell),
      ),
      findsOneWidget,
    );
  });

  testWidgets('without onTap it adds no ripple', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: PressableSurface(onTap: null, child: inside)),
      ),
    );
    expect(find.byType(InkWell), findsNothing);
  });
}
