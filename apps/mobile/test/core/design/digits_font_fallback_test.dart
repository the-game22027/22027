import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/match_typography.dart';

/// Oswald draws digits only. A line like "+3 نقطة" in the digits style needs a fallback for the
/// Arabic letters, or they render as empty boxes (seen in the MINES result).
void main() {
  test(
    'the digits style falls back to Readex Pro for letters Oswald lacks',
    () {
      final digits = buildNightMatchTheme()
          .extension<MatchTypography>()!
          .digits;
      expect(digits.fontFamily, 'Oswald');
      expect(digits.fontFamilyFallback, contains('ReadexPro'));
    },
  );
}
