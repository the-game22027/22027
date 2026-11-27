import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'dart_sources.dart';

/// Screens take colours and type from the design tokens (`lib/core/design/`), never as raw values,
/// so a token change reaches every screen (screens-plan §5, AGENTS.md §3). The theme itself and
/// the design folder are where raw values live. `Colors.transparent` is fine anywhere.
final _rawStylePatterns = {
  'RAW_COLOR': RegExp(r'Color\(0x'),
  'MATERIAL_COLOR': RegExp(r'\bColors\.(?!transparent\b)'),
  'RAW_FONT': RegExp(r'fontFamily:'),
};

bool _isAllowedToHoldRawStyles(String path) =>
    path.startsWith('lib/core/design/') || path == 'lib/app/theme.dart';

/// Files written before the rule, as `RULE: path`. They may only leave this list.
const _rawStyleAllowlist = {
  'MATERIAL_COLOR: lib/features/server_status/presentation/server_status_screen.dart',
};

List<String> findRawStyleViolations() => [
  for (final path in listHandWrittenDartFiles(['lib']))
    if (!_isAllowedToHoldRawStyles(path))
      for (final MapEntry(key: rule, value: pattern)
          in _rawStylePatterns.entries)
        if (pattern.hasMatch(File(path).readAsStringSync())) '$rule: $path',
]..sort();

void main() {
  final violations = findRawStyleViolations();

  test('screens use the design tokens, not raw colours or fonts', () {
    expect(
      violations.where((violation) => !_rawStyleAllowlist.contains(violation)),
      isEmpty,
      reason:
          'Use NightMatchColors, MatchSpacing and context.matchText (lib/core/design/).',
    );
  });

  test('the allowlist holds only files that still break the rule', () {
    expect(_rawStyleAllowlist.difference(violations.toSet()), isEmpty);
  });
}
