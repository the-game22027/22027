import 'dart:ui';

/// The "Midnight" colours of the design (ADR-0035): a navy night, a grass-green accent. The canvas still
/// draws the older night-match colours; `tool/svg/theme_colors.py` maps one to the other.
abstract final class NightMatchColors {
  /// The night behind the app screens.
  static const pitchNight = Color(0xFF080D1C);

  /// The darker studio floor behind البازر.
  static const studioNight = Color(0xFF070C1A);

  /// Chalk lines and faint markings.
  static const chalk = Color(0xFFE2E9FA);

  /// Text and icons on dark surfaces.
  static const ink = Color(0xFFF2F5FB);

  /// The one accent: grass green, also "me", buttons and points.
  static const accent = Color(0xFF4ADE80);

  /// The opponent.
  static const rival = Color(0xFFFFA24C);

  static const wrong = Color(0xFFFF4D6A);
  static const right = Color(0xFF2EF2A6);

  /// Cool floodlight white.
  static const floodlight = Color(0xFFE6EEFF);

  /// A solid card on the pitch (everything read or tapped sits on one).
  static const card = Color(0xFF0F1529);

  /// [card] as frosted glass: the world behind shows through it, blurred (`GlassEdge.frosted`).
  static const glassCard = Color(0x9E0F1529);

  /// Fields, tabs and secondary buttons, one step above a card.
  static const raised = Color(0xFF161E36);

  /// The highlighted row (my row in a ranking, my avatar).
  static const raisedHigh = Color(0xFF1F2944);

  /// Secondary text and icons.
  static const muted = Color(0xFF8F9AB6);

  /// Text on the accent.
  static const onAccent = Color(0xFF052E16);

  /// Borders of cards and fields: chalk at 16 %.
  static const line = Color(0x29E2E9FA);

  /// Dividers and faint borders: chalk at 10 %.
  static const faintLine = Color(0x1AE2E9FA);

  /// A control that cannot be used now.
  static const disabled = Color(0xFF3D4A6B);

  /// The empty dots of a pager, the empty track of a switch.
  static const track = Color(0xFF283350);

  /// The strip that says the device is offline.
  static const warningStrip = Color(0xFF2A1A0C);

  /// The referee's yellow card (a warning, not a refusal); also RADAR's close-but-not-right tile.
  static const yellowCard = Color(0xFFFFD23F);
}
