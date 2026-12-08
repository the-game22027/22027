import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test file: loads the app's bundled fonts, so golden pictures show the real
/// Night match type (Lalezar, Readex Pro, Oswald) instead of the test font's boxes.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadFontFamily('Lalezar', ['Lalezar-Regular']);
  await _loadFontFamily('ReadexPro', [
    'ReadexPro-400',
    'ReadexPro-500',
    'ReadexPro-600',
  ]);
  await _loadFontFamily('Oswald', ['Oswald-600', 'Oswald-700']);
  for (final family in _wordmarkFamilies) {
    await _loadFontFamily(family, ['wordmarks/$family']);
  }
  await _loadMaterialIcons();
  await testMain();
}

const _wordmarkFamilies = [
  'Bungee',
  'BlackOpsOne',
  'RubikMonoOne',
  'SairaStencilOne',
  'AbrilFatface',
  'VT323',
  'RussoOne',
  'Anton',
  'Righteous',
  'ArchivoBlack',
  'BungeeOutline',
  'BebasNeue',
  'Orbitron',
  'Monoton',
  'AlfaSlabOne',
  'Cinzel',
];

/// Icons come from the Flutter SDK (`FLUTTER_ROOT`, set by `flutter test`); without it the
/// goldens would show empty boxes.
Future<void> _loadMaterialIcons() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null) return;
  final file = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (!file.existsSync()) return;
  final loader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  await loader.load();
}

Future<void> _loadFontFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}
