import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/prediction_phase.dart';
import 'package:the_game/features/home/presentation/widgets/hub_match_card_footer.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: buildNightMatchTheme(),
  locale: const Locale('ar'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: child),
);

HubMatch _finishedMatch() => HubMatch(
  id: 'm-1',
  competitionId: 'c-1',
  competitionName: 'الدوري الإنجليزي',
  homeTeam: const HubTeam(id: 't-1', name: 'أتلتيكو'),
  awayTeam: const HubTeam(id: 't-2', name: 'إنتر'),
  kickoffAt: DateTime.utc(2026, 11, 24, 19, 45),
  status: HubMatchStatus.finished,
  isPredictable: false,
);

Future<AppLocalizations> _localizations(WidgetTester tester) async {
  late AppLocalizations l10n;
  await tester.pumpWidget(
    _wrap(
      Builder(
        builder: (context) {
          l10n = AppLocalizations.of(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return l10n;
}

void main() {
  testWidgets('a finished card shows the points and the tier reason', (
    tester,
  ) async {
    final l10n = await _localizations(tester);
    final footer = buildMatchCardFooter(
      phase: PredictionPhase.finished,
      match: _finishedMatch(),
      own: const HubOwnPrediction(
        homeGoals: 2,
        awayGoals: 0,
        isLocked: true,
        points: 1,
        explanation: 'WINNER_ONLY',
      ),
      nowUtc: DateTime.utc(2026, 11, 24, 22),
      l10n: l10n,
    );

    expect(footer, contains('+1 نقطة'));
    expect(footer, contains('(جبت الفايز)'));
  });

  testWidgets('an unknown tier adds no reason in parentheses', (tester) async {
    final l10n = await _localizations(tester);
    final footer = buildMatchCardFooter(
      phase: PredictionPhase.finished,
      match: _finishedMatch(),
      own: const HubOwnPrediction(
        homeGoals: 2,
        awayGoals: 0,
        isLocked: true,
        points: 1,
        explanation: 'SOMETHING_ELSE',
      ),
      nowUtc: DateTime.utc(2026, 11, 24, 22),
      l10n: l10n,
    );

    expect(footer, contains('+1 نقطة'));
    expect(footer, isNot(contains('(')));
  });
}
