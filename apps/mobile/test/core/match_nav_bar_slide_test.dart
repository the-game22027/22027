import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/components/match_nav_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Sliding a finger along the bar goes through the tabs it passes over, skips the play slot, and
/// opens play only when the finger lifts on it (PO, 2026-11-30).
void main() {
  final haptics = <String>[];

  setUp(() {
    haptics.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments as String);
          }
          return null;
        });
  });

  Future<(List<AppTab>, List<String>)> pumpBar(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    bool isCompact = false,
  }) async {
    final selected = <AppTab>[];
    final events = <String>[];
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildNightMatchTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          bottomNavigationBar: MatchNavBar(
            currentTab: AppTab.matches,
            isCompact: isCompact,
            onTabSelected: (tab) {
              selected.add(tab);
              events.add(tab.name);
            },
            onPlayPressed: () => events.add('play'),
          ),
        ),
      ),
    );
    return (selected, events);
  }

  Offset slotCenter(WidgetTester tester, String label) =>
      tester.getCenter(find.text(label).first);

  testWidgets(
    'sliding from the first tab to the last goes through every tab but play',
    (tester) async {
      final (_, events) = await pumpBar(tester);
      final gesture = await tester.startGesture(slotCenter(tester, 'الماتشات'));
      for (final label in ['الترتيب', 'العب', 'الشلة', 'اكتشف']) {
        await gesture.moveTo(slotCenter(tester, label));
      }
      await gesture.up();
      await tester.pump();
      expect(events, ['ranking', 'squad', 'network']);
    },
  );

  testWidgets('lifting the finger on play after a slide opens it', (
    tester,
  ) async {
    final (_, events) = await pumpBar(tester);
    final gesture = await tester.startGesture(slotCenter(tester, 'الماتشات'));
    await gesture.moveTo(slotCenter(tester, 'الترتيب'));
    await gesture.moveTo(slotCenter(tester, 'العب'));
    await gesture.up();
    await tester.pump();
    expect(events, ['ranking', 'play']);
  });

  testWidgets('the same slide works left to right in English', (tester) async {
    final (_, events) = await pumpBar(tester, locale: const Locale('en'));
    final gesture = await tester.startGesture(slotCenter(tester, 'Matches'));
    await gesture.moveTo(slotCenter(tester, 'Ranking'));
    await gesture.moveTo(slotCenter(tester, 'Discover'));
    await gesture.up();
    await tester.pump();
    expect(events.first, 'ranking');
    expect(events.last, 'network');
  });

  testWidgets(
    'a press buzzes lightly, and so does every tab the finger crosses',
    (tester) async {
      await pumpBar(tester);
      final gesture = await tester.startGesture(slotCenter(tester, 'الماتشات'));
      expect(haptics, ['HapticFeedbackType.selectionClick']);
      await gesture.moveTo(slotCenter(tester, 'الترتيب'));
      expect(haptics, hasLength(2));
      await gesture.up();
    },
  );

  testWidgets('a plain tap on a tab selects it once', (tester) async {
    final (_, events) = await pumpBar(tester);
    await tester.tap(find.text('الشلة'));
    await tester.pump();
    expect(events, ['squad']);
  });

  testWidgets(
    'shrunk, the bar keeps its height, drops the labels, narrows, and still works',
    (tester) async {
      final (_, events) = await pumpBar(tester, isCompact: true);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('الماتشات'), findsNothing);
      // Same height, narrower: it pulls in from both sides.
      final bar = tester.getSize(find.byType(GlassEdge).first);
      expect(bar.height, 64);
      expect(bar.width, lessThan(390 - 2 * 10));
      await tester.tapAt(
        tester.getCenter(find.byType(GlassEdge).first) + const Offset(80, 0),
      );
      await tester.pump();
      expect(events, isNotEmpty);
    },
  );
}
