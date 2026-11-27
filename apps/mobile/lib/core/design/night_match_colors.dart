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

  /// A solid card on the pitch (everything read or tapped sits on one).
  static const card = Color(0xFF0E1B14);

  /// Fields, tabs and secondary buttons, one step above a card.
  static const raised = Color(0xFF15261C);

  /// The highlighted row (my row in a ranking, my avatar).
  static const raisedHigh = Color(0xFF1D3326);

  /// Secondary text and icons.
  static const muted = Color(0xFF93A89A);

  /// Text on amber.
  static const onAmber = Color(0xFF1A1200);

  /// Borders of cards and fields: chalk at 16 %.
  static const line = Color(0x29EEF3EA);

  /// Dividers and faint borders: chalk at 10 %.
  static const faintLine = Color(0x1AEEF3EA);

  /// A control that cannot be used now.
  static const disabled = Color(0xFF3E5446);

  /// The empty dots of a pager, the empty track of a switch.
  static const track = Color(0xFF2A4033);

  /// The strip that says the device is offline.
  static const warningStrip = Color(0xFF2A1A0C);

  /// The referee's yellow card (a warning, not a refusal).
  static const yellowCard = Color(0xFFFFD23F);
}
