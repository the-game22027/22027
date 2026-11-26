/// The import rules of ADR-0028, as a pure function over one file's imports.
library;

import 'dart:io';

import 'dart_sources.dart';

/// Packages the plain-Dart domain layer may use.
const _packagesAllowedInDomain = {
  'package:freezed_annotation/',
  'package:meta/',
  'package:collection/',
};

/// `core/` areas the domain layer may use: plain-Dart models, errors, and the typed JSON
/// reader (no framework), so a model can sit next to the function that reads it.
const _coreAreasAllowedInDomain = {'models', 'errors', 'json'};

const engineToRegistry = 'lib/features/battles/games/game_registry.dart';

/// Every rule [libPath] breaks, one line each: `RULE: lib/from.dart -> import`.
List<String> findImportRuleViolations(String libPath, List<String> imports) {
  final from = findPlaceOfLibFile(libPath);
  final violations = <String>[];
  void add(String rule, String import) =>
      violations.add('$rule: $libPath -> $import');

  for (final import in imports) {
    if (import.startsWith('package:api_client') &&
        from.layer != 'data' &&
        from.coreArea != 'network') {
      add('API_CLIENT_OUTSIDE_DATA', import);
    }
    final target = resolveImportToLibPath(libPath, import);
    if (from.layer == 'domain' &&
        target == null &&
        !import.startsWith('dart:') &&
        !_packagesAllowedInDomain.any(import.startsWith)) {
      add('DOMAIN_IMPORTS_PACKAGE', import);
    }
    if (target == null) continue;
    final to = findPlaceOfLibFile(target);

    if (from.layer == 'domain') {
      final sameModuleDomain = to.module == from.module && to.layer == 'domain';
      // A game's (or the lobby's) domain builds on the engine's domain and on shared pieces.
      final sharedBattleDomain =
          (_gameOf(from.module) != null || from.module == 'battles/lobby') &&
          to.layer == 'domain' &&
          (to.module == 'battles/engine' ||
              to.module == 'battles/games/shared');
      final allowedCore = _coreAreasAllowedInDomain.contains(to.coreArea);
      if (!sameModuleDomain && !allowedCore && !sharedBattleDomain) {
        add('DOMAIN_IMPORTS_LAYER', import);
      }
    }
    if (from.layer == 'presentation' && to.layer == 'data') {
      add('PRESENTATION_IMPORTS_DATA', import);
    }
    if (from.layer == 'data' && to.layer == 'presentation') {
      add('DATA_IMPORTS_PRESENTATION', import);
    }
    if (from.isCore && to.feature != null) add('CORE_IMPORTS_FEATURE', import);
    if (from.feature != null &&
        to.feature != null &&
        from.feature != to.feature) {
      add('FEATURE_IMPORTS_FEATURE', import);
    }
    final fromGame = _gameOf(from.module);
    final toGame = _gameOf(to.module);
    if (fromGame != null && toGame != null && fromGame != toGame) {
      add('GAME_IMPORTS_GAME', import);
    }
    if (from.module == 'battles/engine' &&
        toGame != null &&
        target != engineToRegistry) {
      add('ENGINE_IMPORTS_GAME', import);
    }
  }
  return violations;
}

/// `high_press` for `battles/games/high_press`, otherwise null.
String? _gameOf(String? module) {
  const prefix = 'battles/games/';
  if (module == null || !module.startsWith(prefix)) return null;
  final game = module.substring(prefix.length);
  // `games/shared/` holds pieces several games use; any game may import it.
  return game == 'shared' ? null : game;
}

/// Every violation in `lib/`, sorted, for the test and for refreshing the allowlist.
List<String> findAllImportRuleViolations() => [
  for (final path in listHandWrittenDartFiles(['lib']))
    ...findImportRuleViolations(path, readImportsOfFile(path)),
]..sort();

/// Run with `dart run test/architecture/import_rules.dart` to print today's violations.
void main() => stdout.writeln(findAllImportRuleViolations().join('\n'));
