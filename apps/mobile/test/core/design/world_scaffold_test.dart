import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/worlds/world_scaffold.dart';

/// `TEAM-RULES` §3: the world never moves with the keyboard, and nothing covers the lamps.
void main() {
  Future<void> pumpScaffold(
    WidgetTester tester, {
    double keyboard = 0,
    bool reservesFloodlightBand = true,
  }) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        viewInsets: EdgeInsets.only(bottom: keyboard),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: WorldScaffold(
          reservesFloodlightBand: reservesFloodlightBand,
          world: const SizedBox.expand(key: Key('world')),
          body: const Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(key: Key('field'), height: 40, width: 100),
          ),
        ),
      ),
    ),
  );

  testWidgets(
    'the world keeps its place and the body rises with the keyboard',
    (tester) async {
      await pumpScaffold(tester);
      final worldBefore = tester.getRect(find.byKey(const Key('world')));
      final fieldBefore = tester.getRect(find.byKey(const Key('field')));

      await pumpScaffold(tester, keyboard: 300);

      expect(tester.getRect(find.byKey(const Key('world'))), worldBefore);
      expect(
        tester.getRect(find.byKey(const Key('field'))).bottom,
        fieldBefore.bottom - 300,
      );
    },
  );

  testWidgets('content starts under the floodlight band', (tester) async {
    await pumpScaffold(tester);
    final body = tester.getTopLeft(find.byType(FloodlightSafeArea));
    expect(body.dy, 0);
    expect(tester.getTopLeft(find.byType(Align)).dy, floodlightBandHeight);
  });

  testWidgets('a screen whose top bar already reserves the band adds nothing', (
    tester,
  ) async {
    await pumpScaffold(tester, reservesFloodlightBand: false);
    expect(find.byType(FloodlightSafeArea), findsNothing);
    expect(tester.getTopLeft(find.byType(Align)).dy, 0);
  });

  testWidgets('consumed bottom keyboard inset is removed for descendants', (
    tester,
  ) async {
    double? childBottomInset;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          viewInsets: EdgeInsets.only(bottom: 300),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: WorldScaffold(
            world: const SizedBox.expand(),
            body: Builder(
              builder: (context) {
                childBottomInset = MediaQuery.viewInsetsOf(context).bottom;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
    expect(childBottomInset, 0);
  });
}
