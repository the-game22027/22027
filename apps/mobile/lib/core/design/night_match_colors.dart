import 'dart:ui';

/// The "Night match" colours of the design (`docs/design/README.md`), as the Figma variables
/// and the preview artboards use them.
abstract final class NightMatchColors {
  /// The pitch at night, behind the app screens.
  static const pitchNight = Color(0xFF07110C);

  /// The darker studio floor behind البازر.
  static const studioNight = Color(0xFF060F0B);

  /// Chalk lines and faint markings.
  static const chalk = Color(0xFFEEF3EA);

  /// Text and icons on dark surfaces.
  static const ink = Color(0xFFF3F6EF);

  /// The one accent: scoreboard amber, also "me".
  static const amber = Color(0xFFFFB21A);

  /// The opponent.
  static const rival = Color(0xFF5BB8FF);

  static const wrong = Color(0xFFF0443A);
  static const right = Color(0xFF2FD36B);

  /// Warm floodlight white.
  static const floodlight = Color(0xFFFFF4D6);
}
