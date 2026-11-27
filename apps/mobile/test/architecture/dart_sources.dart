/// Reads the app's own Dart files for the architecture tests (ADR-0028): their paths, line
/// counts and the `lib/` files they import. Generated code is left out.
library;

import 'dart:io';

/// Generated files are exempt from every architecture rule.
bool isGeneratedDartFile(String path) =>
    path.endsWith('.g.dart') ||
    path.endsWith('.freezed.dart') ||
    path.startsWith('lib/l10n/generated/');

/// Every hand-written `.dart` file under [folders], as paths relative to `apps/mobile`, sorted.
List<String> listHandWrittenDartFiles(List<String> folders) => [
  for (final folder in folders)
    if (Directory(folder).existsSync())
      for (final entity in Directory(folder).listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart'))
          entity.path.replaceAll(r'\', '/'),
].where((path) => !isGeneratedDartFile(path)).toList()..sort();

int countLinesOfFile(String path) => File(path).readAsLinesSync().length;

final _importPattern = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

/// The imports and exports of [path], as written (`package:…`, `dart:…` or relative).
List<String> readImportsOfFile(String path) => [
  for (final line in File(path).readAsLinesSync())
    if (_importPattern.firstMatch(line) case final match?) match.group(1)!,
];

/// An import as a path under `lib/` (`lib/features/…`), or null when it points outside the app
/// (another package or a `dart:` library).
String? resolveImportToLibPath(String fromPath, String import) {
  const appPackage = 'package:the_game/';
  if (import.startsWith(appPackage)) {
    return 'lib/${import.substring(appPackage.length)}';
  }
  if (import.contains(':')) return null;
  final segments = fromPath.split('/')..removeLast();
  for (final part in import.split('/')) {
    if (part == '..') {
      segments.removeLast();
    } else if (part != '.') {
      segments.add(part);
    }
  }
  return segments.join('/');
}

/// Where a `lib/` file sits: its feature (`battles`), its module inside the feature
/// (`battles/games/high_press`, or the feature itself) and its layer (`domain`, `data`,
/// `presentation`, `application`, or null at the module root).
class SourcePlace {
  const SourcePlace({this.feature, this.module, this.layer, this.coreArea});

  final String? feature;
  final String? module;
  final String? layer;

  /// `network`, `errors`, … for a file under `lib/core/`.
  final String? coreArea;

  bool get isCore => coreArea != null;
}

const _layers = {'domain', 'data', 'presentation', 'application'};

SourcePlace findPlaceOfLibFile(String path) {
  final parts = path.split('/');
  if (parts.length > 2 && parts[1] == 'core') {
    return SourcePlace(coreArea: parts[2].replaceAll('.dart', ''));
  }
  if (parts.length < 4 || parts[1] != 'features') return const SourcePlace();
  final feature = parts[2];
  var moduleEnd = 3;
  if (feature == 'battles' && parts.length > 4) {
    if (parts[3] == 'games' && parts.length > 5) {
      moduleEnd = 5;
    } else if (const {'engine', 'lobby', 'arena'}.contains(parts[3])) {
      moduleEnd = 4;
    }
  }
  final module = parts.sublist(2, moduleEnd).join('/');
  final next = parts.length > moduleEnd ? parts[moduleEnd] : null;
  return SourcePlace(
    feature: feature,
    module: module,
    layer: _layers.contains(next) ? next : null,
  );
}
