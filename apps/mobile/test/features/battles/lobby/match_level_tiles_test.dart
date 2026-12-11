import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/match_level_tiles.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

void main() {
  testWidgets(
    'each tile shows its icon, name and caption, and a tap picks it',
    (tester) async {
      final picked = <RoomDifficultyLevel>[];
      await pumpMatchLevelTiles(
        tester,
        locale: const Locale('ar'),
        onPick: picked.add,
      );

      expect(find.text('مختلط'), findsOneWidget);
      expect(find.text('من كل حتة'), findsOneWidget);
      expect(find.text('سهل'), findsOneWidget);
      expect(find.text('تسخين'), findsOneWidget);
      expect(find.text('متوسط'), findsOneWidget);
      expect(find.text('ماتش جد'), findsOneWidget);
      expect(find.text('صعب'), findsOneWidget);
      expect(find.text('ديربي نار'), findsOneWidget);
      expect(_icon(AppIcons.levelMixed), findsOneWidget);
      expect(_icon(AppIcons.levelEasy), findsOneWidget);
      expect(_icon(AppIcons.levelMedium), findsOneWidget);
      expect(_icon(AppIcons.levelHard), findsOneWidget);

      expect(
        tester.getSemantics(find.bySemanticsLabel('مختلط')),
        containsSemantics(label: 'مختلط', isSelected: true),
      );

      await tester.tap(find.text('صعب'));
      await tester.pump();
      expect(picked, [RoomDifficultyLevel.hard]);
    },
  );

  testWidgets('a disabled tile does not call onPick', (tester) async {
    final picked = <RoomDifficultyLevel>[];
    await pumpMatchLevelTiles(
      tester,
      locale: const Locale('en'),
      onPick: picked.add,
      isLevelEnabled: (level) => level != RoomDifficultyLevel.hard,
    );

    expect(find.text('Mixed'), findsOneWidget);
    expect(find.text('A bit of everything'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Warm-up'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Proper match'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Derby heat'), findsOneWidget);

    await tester.tap(find.text('Hard'));
    await tester.pump();
    expect(picked, isEmpty);

    await tester.tap(find.text('Easy'));
    await tester.pump();
    expect(picked, [RoomDifficultyLevel.easy]);
  });

  testWidgets('the row fits a narrow width at a larger text scale', (
    tester,
  ) async {
    await pumpMatchLevelTiles(
      tester,
      locale: const Locale('en'),
      width: 320,
      textScale: 1.3,
    );
    await pumpMatchLevelTiles(
      tester,
      locale: const Locale('ar'),
      width: 320,
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });

  for (final language in ['ar', 'en']) {
    testWidgets('medium picked and hard disabled ($language)', (tester) async {
      addTearDown(tester.view.reset);
      await pumpMatchLevelTiles(
        tester,
        locale: Locale(language),
        selected: RoomDifficultyLevel.medium,
        isLevelEnabled: (level) => level != RoomDifficultyLevel.hard,
        width: 390,
        devicePixelRatio: 2,
      );
      await expectLater(
        find.byType(MatchLevelTiles),
        matchesGoldenFile('goldens/match_level_tiles_$language.png'),
      );
    });
  }
}

Finder _icon(AppIcons icon) => find.byWidgetPredicate(
  (widget) => widget is AppIcon && widget.icon == icon,
);

/// Pumps [MatchLevelTiles] with the app theme, fonts and locale.
Future<void> pumpMatchLevelTiles(
  WidgetTester tester, {
  required Locale locale,
  ValueChanged<RoomDifficultyLevel>? onPick,
  RoomDifficultyLevel selected = RoomDifficultyLevel.mixed,
  bool Function(RoomDifficultyLevel level)? isLevelEnabled,
  double width = 390,
  double textScale = 1,
  double devicePixelRatio = 1,
}) async {
  tester.view
    ..physicalSize = Size(width, 220) * devicePixelRatio
    ..devicePixelRatio = devicePixelRatio;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildNightMatchTheme(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(textScale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: Scaffold(
        backgroundColor: NightMatchColors.pitchNight,
        body: Align(
          alignment: Alignment.topCenter,
          child: MatchLevelTiles(
            selected: selected,
            onPick: onPick ?? (_) {},
            isLevelEnabled: isLevelEnabled,
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 400)),
  );
  await tester.pump();
}
