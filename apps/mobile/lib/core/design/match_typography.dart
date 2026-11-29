import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';

/// The text styles of the Night match design: Lalezar for headlines, Readex Pro for everything
/// read or tapped, Oswald for numbers (scores, timers, codes). Read them with `context.matchText`.
@immutable
class MatchTypography extends ThemeExtension<MatchTypography> {
  const MatchTypography({
    required this.headlineLarge,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.caption,
    required this.button,
    required this.digits,
  });

  /// Screen titles such as "يلا نلعب" on a full-screen world.
  final TextStyle headlineLarge;

  /// Screen titles: "الشلة", "الترتيب".
  final TextStyle headline;

  /// Section and sheet titles.
  final TextStyle title;
  final TextStyle body;

  /// Names in rows, chip labels.
  final TextStyle label;

  /// Hints and secondary lines, in muted ink.
  final TextStyle caption;
  final TextStyle button;

  /// Scores, timers and codes; set the size with `copyWith`.
  final TextStyle digits;

  static const nightMatch = MatchTypography(
    headlineLarge: TextStyle(
      fontFamily: 'Lalezar',
      fontSize: 52,
      height: 1.15,
      color: NightMatchColors.ink,
    ),
    headline: TextStyle(
      fontFamily: 'Lalezar',
      fontSize: 40,
      height: 1.2,
      color: NightMatchColors.ink,
    ),
    title: TextStyle(
      fontFamily: 'ReadexPro',
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 1.3,
      color: NightMatchColors.ink,
    ),
    body: TextStyle(
      fontFamily: 'ReadexPro',
      fontSize: 16,
      height: 1.7,
      color: NightMatchColors.ink,
    ),
    label: TextStyle(
      fontFamily: 'ReadexPro',
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: NightMatchColors.ink,
    ),
    caption: TextStyle(
      fontFamily: 'ReadexPro',
      fontSize: 12,
      height: 1.5,
      color: NightMatchColors.muted,
    ),
    button: TextStyle(
      fontFamily: 'ReadexPro',
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.2,
    ),
    digits: TextStyle(
      fontFamily: 'Oswald',
      // Oswald has no Arabic letters: a mixed line like "+3 نقطة" would show empty boxes.
      fontFamilyFallback: ['ReadexPro'],
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1.1,
      color: NightMatchColors.ink,
    ),
  );

  @override
  MatchTypography copyWith({
    TextStyle? headlineLarge,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? button,
    TextStyle? digits,
  }) => MatchTypography(
    headlineLarge: headlineLarge ?? this.headlineLarge,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    body: body ?? this.body,
    label: label ?? this.label,
    caption: caption ?? this.caption,
    button: button ?? this.button,
    digits: digits ?? this.digits,
  );

  @override
  MatchTypography lerp(MatchTypography? other, double t) {
    if (other == null) return this;
    TextStyle blend(TextStyle from, TextStyle to) =>
        TextStyle.lerp(from, to, t)!;
    return MatchTypography(
      headlineLarge: blend(headlineLarge, other.headlineLarge),
      headline: blend(headline, other.headline),
      title: blend(title, other.title),
      body: blend(body, other.body),
      label: blend(label, other.label),
      caption: blend(caption, other.caption),
      button: blend(button, other.button),
      digits: blend(digits, other.digits),
    );
  }
}

extension MatchTypographyOfContext on BuildContext {
  /// The Night match text styles of the app theme.
  MatchTypography get matchText => Theme.of(this).extension<MatchTypography>()!;
}

/// One size for the title of every page, tab roots and pushed screens alike (PO, 2026-11-29).
extension PageTitleStyle on MatchTypography {
  TextStyle get pageTitle => headline.copyWith(fontSize: 30, height: 1.2);
}
