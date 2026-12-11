import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/leagues/league_logo.dart';
import 'package:the_game/core/design/leagues/league_logos.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_topic_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';
import 'package:vector_graphics/vector_graphics.dart';

void main() {
  test('every known slug ships its logo file', () {
    for (final slug in knownLeagueSlugs) {
      expect(
        File(leagueLogoAssetPath(slug)).existsSync(),
        isTrue,
        reason: slug,
      );
    }
  });

  testWidgets('a known slug draws its compiled logo', (tester) async {
    await _pumpInApp(tester, const LeagueLogo(slug: 'premier-league'));
    expect(find.byType(VectorGraphic), findsOneWidget);
    expect(find.byType(AppIcon), findsNothing);
  });

  testWidgets('an unknown slug shows the muted ball, never an error', (
    tester,
  ) async {
    await _pumpInApp(tester, const LeagueLogo(slug: 'unknown-x', size: 30));
    final ball = tester.widget<AppIcon>(find.byType(AppIcon));
    expect(ball.icon, AppIcons.ball);
    expect(ball.size, 30);
    expect(ball.color, NightMatchColors.muted);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every topic card and the General card carry their logo', (
    tester,
  ) async {
    await _pumpInApp(tester, _topicRow(locale: const Locale('ar')));
    final slugs = tester
        .widgetList<LeagueLogo>(find.byType(LeagueLogo))
        .map((logo) => logo.slug);
    expect(slugs, ['general', 'premier-league', 'world-cup']);
  });

  for (final language in ['ar', 'en']) {
    testWidgets('topic row with logos, one picked ($language)', (tester) async {
      await _pumpInApp(
        tester,
        _topicRow(locale: Locale(language)),
        locale: Locale(language),
        size: const Size(390, 120),
      );
      await expectLater(
        find.byType(RoomTopicRow),
        matchesGoldenFile('goldens/league_topic_row_$language.png'),
      );
    });
  }
}

Widget _topicRow({required Locale locale}) {
  final arabic = locale.languageCode == 'ar';
  return RoomTopicRow(
    topics: [
      BattleTopic(
        slug: 'premier-league',
        name: arabic ? 'الإنجليزي' : 'Premier League',
        roundCounts: const {},
      ),
      BattleTopic(
        slug: 'world-cup',
        name: arabic ? 'كأس العالم' : 'World Cup',
        roundCounts: const {},
      ),
    ],
    pickedSlugs: const ['world-cup'],
    onPickGeneral: () {},
    onToggle: (_) {},
  );
}

/// Pumps [child] in the app theme, then lets the compiled SVGs load.
Future<void> _pumpInApp(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('ar'),
  Size size = const Size(390, 200),
}) async {
  tester.view
    ..physicalSize = size * 2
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
        backgroundColor: NightMatchColors.pitchNight,
        body: Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 400)),
  );
  await tester.pump();
}
