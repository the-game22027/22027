import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/nav_tab_button.dart';
import 'package:the_game/core/design/icons/app_icons.dart';

void main() {
  testWidgets('a tab shows no press effect, only its icon and title change', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildNightMatchTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 90,
            height: 56,
            child: NavTabButton(
              icon: AppIcons.calendar,
              label: 'Matches',
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    final press = tester.widget<InkResponse>(find.byType(InkResponse));
    expect(press.splashFactory, NoSplash.splashFactory);
    expect(press.highlightColor, Colors.transparent);
    expect(press.splashColor, Colors.transparent);
  });
}
