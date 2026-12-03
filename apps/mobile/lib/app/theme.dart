import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The Night match theme (`docs/design/README.md`): one dark look for the whole app. Screens read
/// colours and spacing from `NightMatchColors` and `MatchSpacing`, text from `context.matchText`;
/// the Material parts below only make stock widgets (fields, dialogs, snack bars) match.
ThemeData buildNightMatchTheme() {
  const fieldShape = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(MatchRadius.medium)),
    borderSide: BorderSide(color: NightMatchColors.line, width: 1.5),
  );
  return ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'ReadexPro',
    scaffoldBackgroundColor: NightMatchColors.pitchNight,
    // The same press answer on every button, row and card (PO, 2026-12-03): an accent ripple and a
    // faint wash while the finger is down. `PressableSurface` is how a card gets it.
    splashFactory: InkRipple.splashFactory,
    splashColor: NightMatchColors.accent.withValues(alpha: 0.16),
    highlightColor: NightMatchColors.chalk.withValues(alpha: 0.06),
    colorScheme: const ColorScheme.dark(
      primary: NightMatchColors.accent,
      onPrimary: NightMatchColors.onAccent,
      secondary: NightMatchColors.rival,
      surface: NightMatchColors.card,
      onSurface: NightMatchColors.ink,
      error: NightMatchColors.wrong,
      outline: NightMatchColors.line,
    ),
    // A small, quiet label: a dark chip with a faint line, short text, a gentle fade (PO,
    // 2026-11-30). It shows on a long press and leaves on its own.
    tooltipTheme: TooltipThemeData(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      margin: const EdgeInsets.symmetric(horizontal: MatchSpacing.screenGutter),
      verticalOffset: 30,
      decoration: BoxDecoration(
        color: NightMatchColors.raisedHigh.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(MatchRadius.small),
        border: Border.all(color: NightMatchColors.faintLine),
      ),
      textStyle: const TextStyle(
        fontFamily: 'ReadexPro',
        fontSize: 12,
        height: 1.3,
        color: NightMatchColors.ink,
      ),
      showDuration: const Duration(milliseconds: 1400),
      exitDuration: const Duration(milliseconds: 180),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: NightMatchColors.raised,
      border: fieldShape,
      enabledBorder: fieldShape,
      focusedBorder: fieldShape.copyWith(
        borderSide: const BorderSide(
          color: NightMatchColors.accent,
          width: 1.5,
        ),
      ),
      errorBorder: fieldShape.copyWith(
        borderSide: const BorderSide(color: NightMatchColors.wrong, width: 1.5),
      ),
      hintStyle: const TextStyle(color: NightMatchColors.muted),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: NightMatchColors.accent,
    ),
    extensions: const [MatchTypography.nightMatch],
  );
}
