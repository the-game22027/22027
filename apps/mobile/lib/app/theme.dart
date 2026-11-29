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
    colorScheme: const ColorScheme.dark(
      primary: NightMatchColors.amber,
      onPrimary: NightMatchColors.onAmber,
      secondary: NightMatchColors.rival,
      surface: NightMatchColors.card,
      onSurface: NightMatchColors.ink,
      error: NightMatchColors.wrong,
      outline: NightMatchColors.line,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: NightMatchColors.raised,
      border: fieldShape,
      enabledBorder: fieldShape,
      focusedBorder: fieldShape.copyWith(
        borderSide: const BorderSide(color: NightMatchColors.amber, width: 1.5),
      ),
      errorBorder: fieldShape.copyWith(
        borderSide: const BorderSide(color: NightMatchColors.wrong, width: 1.5),
      ),
      hintStyle: const TextStyle(color: NightMatchColors.muted),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: NightMatchColors.amber,
    ),
    extensions: const [MatchTypography.nightMatch],
  );
}
