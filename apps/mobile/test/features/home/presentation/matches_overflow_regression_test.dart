import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/home/domain/repositories/matches_hub_repository.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/presentation/view_models/matches_competition_filter.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_view_model.dart';
import 'package:the_game/features/home/presentation/views/home_screen.dart';
import 'package:the_game/features/home/presentation/views/match_details_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../fake_matches_hub_repository.dart';
import '../matches_overflow_fixtures.dart';

class _FixedDayOffset extends MatchesDayOffsetNotifier {
  _FixedDayOffset(this.initial);
  final int initial;

  @override
  int build() => initial;
}

Future<ProviderContainer> _pumpMatchesSurface(
  WidgetTester tester, {
  required Size size,
  required Locale locale,
  required MatchesHubRepository repository,
  required Widget child,
  int dayOffset = 0,
  bool settle = true,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      homeClockProvider.overrideWithValue(() => sampleNowUtc),
      matchesHubRepositoryProvider.overrideWithValue(repository),
      matchesDayOffsetProvider.overrideWith(() => _FixedDayOffset(dayOffset)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        builder: (context, appChild) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            size: size,
            padding: const EdgeInsets.only(top: 44, bottom: 24),
            textScaler: const TextScaler.linear(1.3),
          ),
          child: appChild!,
        ),
        theme: buildNightMatchTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }
  return container;
}

void main() {
  for (final size in const [Size(360, 640), Size(390, 844)]) {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      final isAr = locale.languageCode == 'ar';
      final label =
          '${size.width.toInt()}x${size.height.toInt()} (${locale.languageCode}, 1.3x)';

      testWidgets('matches tab has no RenderFlex overflow at $label', (
        tester,
      ) async {
        final repo = buildLongNamesMatchesHub(isArabic: isAr);
        final container = await _pumpMatchesSurface(
          tester,
          size: size,
          locale: locale,
          repository: repo,
          child: const HomeScreen(),
        );
        for (var step = 0; step < 5; step++) {
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -350),
          );
          await tester.pumpAndSettle();
        }
        container.read(matchesCompetitionFilterProvider.notifier).choose({
          'c-2',
        });
        await tester.pumpAndSettle();

        await _pumpMatchesSurface(
          tester,
          size: size,
          locale: locale,
          repository: repo,
          dayOffset: 1,
          child: const HomeScreen(),
        );
        await _pumpMatchesSurface(
          tester,
          size: size,
          locale: locale,
          repository: repo,
          settle: false,
          child: const MatchDetailsScreen(matchId: 'm-fin'),
        );
        // The details screen schedules timers (reveal and refresh); end it and let them run out.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(minutes: 2));
      });
    }
  }
}
