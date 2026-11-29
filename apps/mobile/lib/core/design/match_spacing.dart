/// Spacing, corner radii and sizes of the Night match design, as the preview artboards use them
/// (`design/preview/project/`). Screens use these names, never raw numbers.
library;

abstract final class MatchSpacing {
  static const tiny = 4.0;
  static const small = 8.0;
  static const medium = 12.0;
  static const large = 16.0;
  static const extraLarge = 24.0;
  static const huge = 32.0;

  /// The side margin of every screen.
  static const screenGutter = 16.0;

  /// Space under the last button, above the home indicator.
  static const bottomSafeGap = 34.0;
}

abstract final class MatchRadius {
  /// Small buttons inside a row (remove, stepper).
  static const small = 10.0;

  /// Buttons, fields and list rows.
  static const medium = 14.0;

  /// Game cards and tiles.
  static const large = 18.0;

  /// Solid cards.
  static const card = 22.0;

  /// The top corners of a bottom sheet.
  static const sheet = 28.0;

  /// Pills, chips and segmented tabs.
  static const pill = 999.0;
}

abstract final class MatchSizes {
  /// The main button of a screen.
  static const buttonHeight = 56.0;

  /// The smallest thing a finger may tap.
  static const touchTarget = 44.0;

  static const avatar = 36.0;
}
