import 'package:flutter_test/flutter_test.dart';

import 'dart_sources.dart';
import 'file_length_allowlist.dart';

/// No Dart file longer than 200 lines (CLAUDE.md §5, ADR-0028). Files over it before the rule
/// sit in [fileLengthAllowlist] with their length then: they may only shrink, and leave the
/// list once they fit.
const maxLinesPerFile = 200;

void main() {
  final files = listHandWrittenDartFiles(['lib', 'test', 'test_live']);

  test('no hand-written Dart file is longer than $maxLinesPerFile lines', () {
    final tooLong = [
      for (final path in files)
        if (!fileLengthAllowlist.containsKey(path) &&
            countLinesOfFile(path) > maxLinesPerFile)
          '$path (${countLinesOfFile(path)} lines)',
    ];
    expect(
      tooLong,
      isEmpty,
      reason: 'Split these by responsibility before committing.',
    );
  });

  test('a file on the allowlist never grows', () {
    final grown = [
      for (final MapEntry(key: path, value: limit)
          in fileLengthAllowlist.entries)
        if (files.contains(path) && countLinesOfFile(path) > limit)
          '$path: ${countLinesOfFile(path)} lines, allowed $limit',
    ];
    expect(grown, isEmpty);
  });

  test('the allowlist holds only files that are still too long', () {
    final stale = [
      for (final path in fileLengthAllowlist.keys)
        if (!files.contains(path) || countLinesOfFile(path) <= maxLinesPerFile)
          path,
    ];
    expect(
      stale,
      isEmpty,
      reason: 'Remove these from file_length_allowlist.dart.',
    );
  });
}
