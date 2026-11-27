import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/onboarding/presentation/widgets/match_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../helpers/component_golden.dart';

List<Widget> _buildAllMatchCardStates(Locale locale) {
  final l10n = lookupAppLocalizations(locale);
  final isArabic = locale.languageCode == 'ar';
  return [
    MatchCard(
      state: MatchCardState.open,
      homeName: isArabic ? 'برشلونة' : 'Barcelona',
      awayName: isArabic ? 'بايرن ميونخ' : 'Bayern Munich',
      homeCode: 'BAR',
      awayCode: 'BAY',
      kickoffLabel: isArabic ? '10:00 م' : '10:00 PM',
      pillLabel: l10n.matchesCardOpenPill,
      footerText: l10n.matchesCardOpenFooter,
      versusLabel: l10n.matchesCardVersus,
      onIncrementHome: () {},
      onDecrementHome: () {},
      onIncrementAway: () {},
      onDecrementAway: () {},
    ),
    MatchCard(
      state: MatchCardState.predicted,
      homeName: isArabic ? 'ريال مدريد' : 'Real Madrid',
      awayName: isArabic ? 'ليفربول' : 'Liverpool',
      homeCode: 'RMA',
      awayCode: 'LIV',
      kickoffLabel: isArabic ? '10:00 م' : '10:00 PM',
      pillLabel: l10n.matchesCardPredictedPill,
      footerText: l10n.matchesCardPredictedFooter('05:32:10'),
      homeScoreText: '2',
      awayScoreText: '1',
      versusLabel: l10n.matchesCardVersus,
      onIncrementHome: () {},
      onDecrementHome: () {},
      onIncrementAway: () {},
      onDecrementAway: () {},
    ),
    MatchCard(
      state: MatchCardState.live,
      homeName: isArabic ? 'مانشستر سيتي' : 'Man City',
      awayName: isArabic ? 'بنفيكا' : 'Benfica',
      homeCode: 'MCI',
      awayCode: 'BEN',
      kickoffLabel: isArabic ? '7:45 م' : '7:45 PM',
      pillLabel: l10n.matchesCardLivePill('67'),
      footerText: isArabic
          ? 'توقعك: سيتي يكسب 2-0 · 3 من صحابك توقعوا'
          : 'Your pick: City wins 2-0 · 3 friends predicted',
      homeScoreText: '1',
      awayScoreText: '1',
      versusLabel: l10n.matchesCardVersus,
    ),
    MatchCard(
      state: MatchCardState.finished,
      homeName: isArabic ? 'أتلتيكو مدريد' : 'Atletico Madrid',
      awayName: isArabic ? 'إنتر' : 'Inter',
      homeCode: 'ATM',
      awayCode: 'INT',
      kickoffLabel: isArabic ? '7:45 م' : '7:45 PM',
      pillLabel: l10n.matchesCardFinishedPill,
      footerText: isArabic
          ? 'توقعك: أتلتيكو يكسب 2-0 · +1 نقطة (جبت الفايز)'
          : 'Your pick: Atletico wins 2-0 · +1 pt (right winner)',
      homeScoreText: '2',
      awayScoreText: '1',
      versusLabel: l10n.matchesCardVersus,
    ),
    MatchCard(
      state: MatchCardState.postponed,
      homeName: isArabic ? 'بيراميدز' : 'Pyramids',
      awayName: isArabic ? 'المصري' : 'Al Masry',
      homeCode: 'PYR',
      awayCode: 'MAS',
      kickoffLabel: isArabic ? 'كان 8:00 م' : 'Was 8:00 PM',
      pillLabel: l10n.matchesCardPostponedPill,
      footerText: l10n.matchesCardPostponedFooter,
      versusLabel: l10n.matchesCardVersus,
    ),
    MatchCard(
      state: MatchCardState.cancelled,
      homeName: isArabic ? 'بيراميدز' : 'Pyramids',
      awayName: isArabic ? 'المصري' : 'Al Masry',
      homeCode: 'PYR',
      awayCode: 'MAS',
      kickoffLabel: isArabic ? 'كان 8:00 م' : 'Was 8:00 PM',
      pillLabel: l10n.matchesCardCancelledPill,
      footerText: l10n.matchesCardCancelledFooter,
      versusLabel: l10n.matchesCardVersus,
    ),
  ];
}

void main() {
  testWidgets('every MatchCard state matches its artboard in AR and EN', (
    tester,
  ) async {
    const ar = Locale('ar');
    await pumpComponentsOnPhone(
      tester,
      _buildAllMatchCardStates(ar),
      locale: ar,
      height: 1380,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/match_cards_ar.png'),
    );

    const en = Locale('en');
    await pumpComponentsOnPhone(
      tester,
      _buildAllMatchCardStates(en),
      locale: en,
      height: 1380,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/match_cards_en.png'),
    );
  });
}
