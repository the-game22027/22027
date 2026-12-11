import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Pumps a [BattleBar] at [logicalSize] with the app theme, fonts and locale.
Future<void> pumpBattleBar(
  WidgetTester tester, {
  required Locale locale,
  required int myScore,
  required int rivalScore,
  required bool rivalIsBot,
  required int segmentCount,
  int segmentNo = 1,
  bool disableAnimations = false,
  double textScale = 1,
  Size logicalSize = const Size(390, 280),
  double devicePixelRatio = 1,
  String? myName,
  String? rivalName,
}) async {
  final arabic = locale.languageCode == 'ar';
  tester.view
    ..physicalSize = logicalSize * devicePixelRatio
    ..devicePixelRatio = devicePixelRatio;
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
          data: media.copyWith(
            disableAnimations: disableAnimations,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: Scaffold(
        backgroundColor: NightMatchColors.pitchNight,
        body: Align(
          alignment: Alignment.topCenter,
          child: RepaintBoundary(
            child: ColoredBox(
              color: NightMatchColors.pitchNight,
              child: BattleBar(
                me: BattleBarSide(
                  initials: arabic ? 'أن' : 'YO',
                  name: myName ?? (arabic ? 'أنت' : 'You'),
                  score: myScore,
                ),
                rival: BattleBarSide(
                  initials: arabic ? 'كر' : 'KA',
                  name: rivalName ?? (arabic ? 'كريم' : 'Karim'),
                  score: rivalScore,
                  isBot: rivalIsBot,
                ),
                gameName: arabic ? 'البازر' : 'Buzzer',
                roundLabel: arabic ? 'الجولة 1' : 'Round 1',
                segmentCount: segmentCount,
                segmentNo: segmentNo,
                onExit: () {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
