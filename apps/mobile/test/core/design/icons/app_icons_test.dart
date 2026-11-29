import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/design/icons/app_icons.dart';

void main() {
  final filesOnDisk = {
    for (final file in Directory('assets/icons').listSync())
      if (file is File && file.path.endsWith('.svg'))
        file.uri.pathSegments.last.replaceAll('.svg', ''): file,
  };

  test('every icon of the enum has its file, and every file has its icon', () {
    final named = AppIcons.values.map((icon) => icon.fileName).toSet();
    expect(
      named.length,
      AppIcons.values.length,
      reason: 'two icons share a file',
    );
    expect(filesOnDisk.keys.toSet(), named);
  });

  test('every icon file is a plain, tintable SVG the build can compile', () {
    for (final entry in filesOnDisk.entries) {
      final text = entry.value.readAsStringSync();
      final reason = 'assets/icons/${entry.key}.svg';
      expect(text, contains('viewBox='), reason: reason);
      expect(text, isNot(contains('<style')), reason: reason);
      expect(text, isNot(contains('<image')), reason: reason);
      expect(text, isNot(contains('<text')), reason: reason);
      expect(text, isNot(contains('aria-')), reason: reason);
      expect(text, isNot(contains('{{')), reason: reason);
      expect(
        RegExp(r'<svg[^>]* (width|height)=').hasMatch(text),
        isFalse,
        reason: reason,
      );
      expect(
        RegExp(r'(fill|stroke)="#').hasMatch(text),
        isFalse,
        reason: '$reason has its own colours',
      );
    }
  });
}
