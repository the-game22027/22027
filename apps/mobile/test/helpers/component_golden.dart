import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Shows [children] stacked on the Night match pitch, on a phone of [height] points (2× pixels),
/// in [locale]: Arabic is right to left, as the artboards are drawn.
Future<void> pumpComponentsOnPhone(
  WidgetTester tester,
  List<Widget> children, {
  Locale locale = const Locale('ar'),
  double height = 844,
}) async {
  tester.view
    ..physicalSize = Size(780, height * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildNightMatchTheme(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(MatchSpacing.screenGutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child in children) ...[
                  child,
                  const SizedBox(height: MatchSpacing.medium),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
