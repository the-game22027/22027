/// The fixed folders of ADR-0028: every feature (and every battle module) holds `domain/`,
/// `data/` and `presentation/`, and each layer only its own kinds of folders.
library;

import 'dart:io';

import 'dart_sources.dart';

/// What each layer may hold. A Dart file sits in one of these folders, never in the layer itself.
const allowedFoldersByLayer = {
  'domain': {
    'models',
    'repositories',
    'use_cases',
    'events',
    'reducers',
    'ports',
  },
  'data': {'services', 'mappers', 'parsers', 'repositories'},
  'presentation': {'view_models', 'views', 'widgets', 'actions'},
};

const _layers = {'domain', 'data', 'presentation'};

/// Every folder rule [path] (a `lib/features/…` file) breaks, as `RULE: path`.
List<String> findFolderRuleViolations(String path) {
  final parts = path.split('/');
  if (parts.length < 4 || parts[1] != 'features') return const [];
  final feature = parts[2];
  final moduleRoot = _findModuleRoot(parts);
  if (moduleRoot == null) return ['NOT_IN_A_MODULE: $path'];
  final rest = parts.sublist(moduleRoot);
  if (rest.length == 1) {
    final module = moduleRoot == 3 ? feature : parts[moduleRoot - 1];
    // A module's root holds its providers; a feature's root also its routes (screens-plan §4).
    final allowedRootFiles = {
      '${module}_providers.dart',
      if (moduleRoot == 3) '${feature}_routes.dart',
    };
    // The two lists that name every game: the data registry and the screens (screens-plan §3.4).
    final isRegistry = const {
      'lib/features/battles/games/game_registry.dart',
      'lib/features/battles/games/game_screens.dart',
    }.contains(path);
    return allowedRootFiles.contains(rest.single) || isRegistry
        ? const []
        : ['FILE_OUTSIDE_LAYERS: $path'];
  }
  final layer = rest.first;
  if (!_layers.contains(layer)) return ['FOLDER_OUTSIDE_LAYERS: $path'];
  if (rest.length == 2) return ['FILE_DIRECTLY_IN_LAYER: $path'];
  final folder = rest[1];
  return allowedFoldersByLayer[layer]!.contains(folder)
      ? const []
      : ['FOLDER_NOT_ALLOWED_IN_$layer: $path'];
}

/// The index of the first part after the module: `lib/features/football/…` → 3, and for battles
/// `engine/`, `lobby/`, `arena/` (the screens around a match), `games/shared/` or `games/<game>/`. Null for a path that is not in one.
int? _findModuleRoot(List<String> parts) {
  if (parts[2] != 'battles') return 3;
  if (parts.length < 5) {
    final isBattlesRootFile = {
      'battles_providers.dart',
      'battles_routes.dart',
    }.contains(parts.last);
    return parts.length == 4 && isBattlesRootFile ? 3 : null;
  }
  if (const {'engine', 'lobby', 'arena'}.contains(parts[3])) return 4;
  if (parts[3] == 'games') {
    if (parts.length == 5) return 4;
    return 5;
  }
  return null;
}

/// Every violation in `lib/features/`, sorted.
List<String> findAllFolderRuleViolations() => [
  for (final path in listHandWrittenDartFiles(['lib/features']))
    ...findFolderRuleViolations(path),
]..sort();

/// Run with `dart run test/architecture/folder_rules.dart` to print today's violations.
void main() => stdout.writeln(findAllFolderRuleViolations().join('\n'));
