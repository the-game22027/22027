/// No Material icons in the app (ADR-0030, UI overhaul TEAM-RULES §4): icons are `AppIcon`s drawn
/// from the canvas SVGs. Files that still use `Icons.` are listed in
/// `material_icons_allowlist.dart` until their owner migrates them.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'dart_sources.dart';
import 'material_icons_allowlist.dart';

final _materialIconUse = RegExp(r'\b(?:Cupertino)?Icons\.\w');

bool _usesMaterialIcons(String path) => File(path).readAsLinesSync().any(
  (line) =>
      !line.trimLeft().startsWith('//') && _materialIconUse.hasMatch(line),
);

void main() {
  final listed = {
    for (final MapEntry(key: folder, value: names)
        in materialIconAllowlist.entries)
      for (final name in names) '$folder/$name',
  };

  test('only listed files use Material icons', () {
    final offenders = [
      for (final path in listHandWrittenDartFiles(['lib']))
        if (_usesMaterialIcons(path) && !listed.contains(path)) path,
    ];
    expect(
      offenders,
      isEmpty,
      reason:
          'Use AppIcon(AppIcons.<name>) from lib/core/design/icons/. '
          'Missing an icon? Ask in Sonnet\'s inbox (tool/svg/README.md).',
    );
  });

  test('the allowlist holds no file that was already migrated', () {
    final stale = [
      for (final path in listed)
        if (!File(path).existsSync() || !_usesMaterialIcons(path)) path,
    ];
    expect(
      stale,
      isEmpty,
      reason: 'Delete these lines from material_icons_allowlist.dart.',
    );
  });
}
