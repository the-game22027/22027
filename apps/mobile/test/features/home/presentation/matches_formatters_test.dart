import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/widgets/details/match_details_header.dart';
import 'package:the_game/features/home/presentation/widgets/details/match_hero_center.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('ar')}) => MaterialApp(
  theme: buildNightMatchTheme(),
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: child),
);

HubMatch _sampleMatch(DateTime kickoffAt) => HubMatch(
  id: 'm-1',
  competitionId: 'c-pl',
  competitionName: 'الدوري الإنجليزي الممتاز',
  roundLabel: 'Matchday 14',
  homeTeam: const HubTeam(id: 't-1', name: 'Chelsea FC'),
  awayTeam: const HubTeam(id: 't-2', name: 'Liverpool FC'),
  kickoffAt: kickoffAt,
  status: HubMatchStatus.scheduled,
  isPredictable: true,
);

void main() {
  testWidgets('formatMatchKickoffTime converts UTC kickoff to local timezone', (
    tester,
  ) async {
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
    final utc = DateTime.utc(2026, 12, 5, 12, 30);
    final local = utc.toLocal();
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final suffix = local.hour >= 12 ? 'م' : 'ص';
    expect(formatMatchKickoffTime(utc, l10n), '$hour12:$minute $suffix');
  });

  testWidgets('MatchHeroKickoff keeps period next to clock and date clean', (
    tester,
  ) async {
    final kickoff = DateTime(2026, 12, 5, 14, 30);
    final match = _sampleMatch(kickoff);
    await tester.pumpWidget(
      _wrap(Builder(builder: (context) => MatchHeroKickoff(match: match))),
    );
    expect(find.text('2:30'), findsOneWidget);
    expect(find.text('م'), findsOneWidget);
    expect(find.text('السبت · \u20665/12\u2069'), findsOneWidget);
    expect(find.textContaining('م ·'), findsNothing);
  });

  testWidgets(
    'the league card shows the competition and round on one line, never cut',
    (tester) async {
      final match = _sampleMatch(DateTime(2026, 12, 5, 14, 30));
      await tester.pumpWidget(_wrap(MatchLeagueCard(match: match)));
      final title = tester.widget<Text>(
        find.descendant(
          of: find.byType(MatchLeagueCard),
          matching: find.byWidgetPredicate(
            (widget) => widget is Text && widget.textSpan != null,
          ),
        ),
      );
      expect(title.overflow, isNot(TextOverflow.ellipsis));
      expect(title.maxLines, 1);
      expect(
        title.textSpan?.toPlainText(),
        contains('الدوري الإنجليزي الممتاز · Matchday 14'),
      );
    },
  );
}
