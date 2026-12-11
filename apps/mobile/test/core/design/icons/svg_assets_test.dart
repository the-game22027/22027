import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Rules for every SVG we ship (tool/svg/README.md), icons and worlds alike.
void main() {
  final files = [
    for (final folder in ['assets/icons', 'assets/worlds', 'assets/leagues'])
      if (Directory(folder).existsSync())
        for (final file in Directory(folder).listSync())
          if (file is File && file.path.endsWith('.svg')) file,
  ];
  final pathData = RegExp(r'\sd="([^"]*)"');

  test('no SVG holds text, an rgba() colour or an opacity of exactly 0', () {
    for (final file in files) {
      final text = file.readAsStringSync();
      expect(text, isNot(contains('<text')), reason: file.path);
      expect(text, isNot(contains('rgba(')), reason: file.path);
      expect(
        RegExp(r'(?<![\w-])(fill-|stroke-)?opacity="0"').hasMatch(text),
        isFalse,
        reason: '${file.path}: vector_graphics_compiler crashes on opacity 0',
      );
    }
  });

  test('no path uses a quadratic curve, which the compiler draws wrong', () {
    for (final file in files) {
      for (final match in pathData.allMatches(file.readAsStringSync())) {
        expect(
          RegExp('[QqTt]').hasMatch(match.group(1)!),
          isFalse,
          reason: '${file.path}: rewrite Q as C (tool/svg/svg_paths.py)',
        );
      }
    }
  });
}
