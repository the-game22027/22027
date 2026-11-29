import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/components/match_nav_bar.dart';
import 'package:the_game/features/home/domain/repositories/matches_hub_repository.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_view_model.dart';
import 'package:the_game/features/home/presentation/views/home_screen.dart';
import 'package:the_game/features/home/presentation/views/match_details_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../matches_hub_fixtures.dart';

class _PresetDayOffset extends MatchesDayOffsetNotifier {
  _PresetDayOffset(this.initial);
  final int initial;

  @override
  int build() => initial;
}

Future<void> _pumpShellChild(
  WidgetTester tester, {
  required Widget child,
  required MatchesHubRepository repository,
  Locale locale = const Locale('ar'),
  double height = 844,
  int dayOffset = 0,
  bool settle = true,
}) async {
  tester.view
    ..physicalSize = Size(780, height * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        homeClockProvider.overrideWithValue(() => sampleNowUtc),
        matchesHubRepositoryProvider.overrideWithValue(repository),
        matchesDayOffsetProvider.overrideWith(
          () => _PresetDayOffset(dayOffset),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildNightMatchTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          extendBody: true,
          bottomNavigationBar: MatchNavBar(
            currentTab: AppTab.matches,
            onTabSelected: (_) {},
            onPlayPressed: () {},
          ),
          body: child,
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('Main and NoMatches match artboards in Arabic and English', (
    tester,
  ) async {
    for (final (locale, suffix, isArabic) in [
      (const Locale('ar'), 'ar', true),
      (const Locale('en'), 'en', false),
    ]) {
      await _pumpShellChild(
        tester,
        child: const HomeScreen(),
        repository: buildSampleMatchesHub(isArabic: isArabic),
        locale: locale,
        height: 1180,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/main_matches_$suffix.png'),
      );

      await _pumpShellChild(
        tester,
        child: const HomeScreen(),
        repository: buildSampleMatchesHub(isArabic: isArabic),
        locale: locale,
        dayOffset: 1,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/no_matches_$suffix.png'),
      );
    }
  });

  testWidgets('the league sheet matches the CompetitionSheet artboard', (
    tester,
  ) async {
    await _pumpShellChild(
      tester,
      child: const HomeScreen(),
      repository: buildSampleMatchesHub(isArabic: true),
    );
    await tester.tap(find.text('كل الدوريات'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('أبطال أوروبا'),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/main_league_sheet_ar.png'),
    );
  });

  testWidgets('Main saved prediction toast & Details match artboards', (
    tester,
  ) async {
    final arRepo = buildSampleMatchesHub(isArabic: true);
    await _pumpShellChild(
      tester,
      child: const HomeScreen(),
      repository: arRepo,
    );
    await tester.scrollUntilVisible(
      find.bySemanticsLabel('زوّد أهداف برشلونة'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('زوّد أهداف برشلونة'));
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/main_saved_toast_ar.png'),
    );
    await tester.pump(const Duration(seconds: 2));

    for (final (locale, suffix, isArabic) in [
      (const Locale('ar'), 'ar', true),
      (const Locale('en'), 'en', false),
    ]) {
      await _pumpShellChild(
        tester,
        child: const MatchDetailsScreen(matchId: 'm-atm'),
        repository: buildSampleMatchesHub(isArabic: isArabic),
        locale: locale,
        height: 1040,
        settle: false,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/match_details_$suffix.png'),
      );
    }
  });
}
