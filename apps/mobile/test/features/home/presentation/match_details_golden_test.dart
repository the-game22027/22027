import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/presentation/views/match_details_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../matches_hub_fixtures.dart';

/// The match details screen in the states the canvas draws (`DetailsNextUpcoming`,
/// `DetailsNextLineups`, `DetailsNextLive`); the finished state is in `home_screens_golden_test`.
Future<void> _pumpDetails(
  WidgetTester tester,
  HubMatchDetailsBundle bundle, {
  required Locale locale,
  required double height,
}) async {
  tester.view
    ..physicalSize = Size(780, height * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final repository = buildSampleMatchesHub(
    isArabic: locale.languageCode == 'ar',
  )..detailsBundle = bundle;
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [matchesHubRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildNightMatchTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: MatchDetailsScreen(matchId: bundle.match.id),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

HubMatch _match({required bool isArabic, required HubMatchStatus status}) {
  final base = buildSampleMatchesHub(isArabic: isArabic).detailsBundle!.match;
  return base.copyWith(
    status: status,
    isPredictable: status == HubMatchStatus.scheduled,
    score: status == HubMatchStatus.live
        ? const HubMatchScore(home: 1, away: 1)
        : null,
    kickoffAt: DateTime.utc(2026, 11, 26, 20),
  );
}

void main() {
  for (final (locale, suffix, isArabic) in [
    (const Locale('ar'), 'ar', true),
    (const Locale('en'), 'en', false),
  ]) {
    testWidgets('before kickoff, lineups not out ($suffix)', (tester) async {
      final match = _match(
        isArabic: isArabic,
        status: HubMatchStatus.scheduled,
      );
      await _pumpDetails(
        tester,
        buildUpcomingDetailsBundle(match, isArabic: isArabic),
        locale: locale,
        height: 1400,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/match_details_upcoming_$suffix.png'),
      );
    });

    testWidgets('before kickoff, lineups out: the MOTM picker ($suffix)', (
      tester,
    ) async {
      final match = _match(
        isArabic: isArabic,
        status: HubMatchStatus.scheduled,
      );
      await _pumpDetails(
        tester,
        buildUpcomingDetailsBundle(
          match,
          isArabic: isArabic,
          withLineups: true,
        ),
        locale: locale,
        height: 1700,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/match_details_lineups_$suffix.png'),
      );
    });

    testWidgets('live ($suffix)', (tester) async {
      final match = _match(isArabic: isArabic, status: HubMatchStatus.live);
      await _pumpDetails(
        tester,
        buildLiveDetailsBundle(match, isArabic: isArabic),
        locale: locale,
        height: 2000,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/match_details_live_$suffix.png'),
      );
    });
  }
}
