import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/presentation/view_models/prediction_phase.dart';
import 'package:the_game/features/home/presentation/views/home_screen.dart';
import 'package:the_game/features/home/presentation/widgets/details/prediction_summary_card.dart';
import 'package:the_game/features/home/presentation/widgets/hub_match_card_tile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../matches_hub_fixtures.dart';

Future<void> _pumpHome(
  WidgetTester tester,
  FakeMatchesHubRepository repo,
) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        homeClockProvider.overrideWithValue(() => sampleNowUtc),
        matchesHubRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp(
        theme: buildNightMatchTheme(),
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const HomeScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'competition sheet lists only leagues with matches on that day and Clear closes immediately',
    (tester) async {
      final repo = buildSampleMatchesHub(isArabic: true);
      await _pumpHome(tester, repo);

      await tester.tap(find.text('كل الدوريات'));
      await tester.pumpAndSettle();

      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.text('أبطال أوروبا')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheet, matching: find.text('المصري')),
        findsOneWidget,
      );
      // Leagues with 0 matches on this day are not shown.
      expect(
        find.descendant(of: sheet, matching: find.text('الإنجليزي')),
        findsNothing,
      );
      expect(
        find.descendant(of: sheet, matching: find.text('الإسباني')),
        findsNothing,
      );

      // Apply Egyptian League filter.
      await tester.tap(
        find.descendant(of: sheet, matching: find.text('المصري')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('وريني دوري واحد'));
      await tester.pumpAndSettle();
      expect(find.text('بيراميدز'), findsOneWidget);
      expect(find.text('برشلونة'), findsNothing);

      // Re-open and tap "مسح": sheet closes at once and shows all leagues again.
      await tester.tap(find.text('دوري واحد'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('مسح'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('مانشستر سيتي'), findsOneWidget);
    },
  );

  testWidgets('missed prediction label renders in red on card and details', (
    tester,
  ) async {
    final repo = buildSampleMatchesHub(isArabic: true);
    final finishedMatch = repo.detailsBundle!.match;
    final bundleNoPick = repo.detailsBundle!.copyWith(ownPrediction: null);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildNightMatchTheme(),
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Column(
            children: [
              HubMatchCardTile(
                match: finishedMatch,
                nowUtc: sampleNowUtc,
                onAdjustPrediction: ({required isHome, required delta}) {},
                onTap: () {},
              ),
              PredictionSummaryCard(
                details: bundleNoPick,
                phase: PredictionPhase.finished,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final missedTexts = tester
        .widgetList<Text>(find.text('ما توقعتش الماتش ده'))
        .toList();
    expect(missedTexts, hasLength(2));
    for (final text in missedTexts) {
      expect(text.style?.color, NightMatchColors.wrong);
    }
  });
}
