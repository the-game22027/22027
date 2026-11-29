import 'package:flutter_test/flutter_test.dart';

import 'import_rule_allowlist.dart';
import 'import_rules.dart';

/// The layer, feature and game boundaries of ADR-0028. Violations from before the rules sit
/// in [importRuleAllowlist], which may only shrink.
void main() {
  final violations = findAllImportRuleViolations();

  test('no new import breaks the layer, feature or game rules', () {
    final added = [
      for (final violation in violations)
        if (!importRuleAllowlist.contains(violation)) violation,
    ];
    expect(added, isEmpty, reason: 'See apps/mobile/README.md, Code layout.');
  });

  test('the allowlist holds only violations that still exist', () {
    final fixed = [
      for (final allowed in importRuleAllowlist)
        if (!violations.contains(allowed)) allowed,
    ];
    expect(
      fixed,
      isEmpty,
      reason: 'Remove these from import_rule_allowlist.dart.',
    );
  });

  group('the rules themselves', () {
    List<String> check(String path, String import) =>
        findImportRuleViolations(path, [import]);

    test('domain is plain Dart', () {
      const model = 'lib/features/football/domain/models/match.dart';
      expect(check(model, 'package:flutter/widgets.dart'), hasLength(1));
      expect(check(model, 'package:freezed_annotation/x.dart'), isEmpty);
      expect(check(model, '../../data/football_service.dart'), hasLength(1));
      expect(check(model, 'package:the_game/core/models/x.dart'), isEmpty);
      expect(check(model, 'package:the_game/core/json/x.dart'), isEmpty);
      expect(
        check(model, 'package:the_game/core/network/x.dart'),
        hasLength(1),
      );
    });

    test('a game\'s domain builds on the engine and shared domains only', () {
      const event = 'lib/features/battles/games/hex/domain/events/x.dart';
      for (final allowed in [
        'package:the_game/features/battles/engine/domain/models/current_round.dart',
        'package:the_game/features/battles/games/shared/domain/models/y.dart',
      ]) {
        expect(check(event, allowed), isEmpty, reason: allowed);
      }
      expect(
        check(
          event,
          'package:the_game/features/battles/engine/data/parsers/y.dart',
        ),
        contains(startsWith('DOMAIN_IMPORTS_LAYER')),
      );
    });

    test('presentation never reaches data, data never reaches presentation', () {
      expect(
        check(
          'lib/features/football/presentation/views/list.dart',
          'package:the_game/features/football/data/football_service.dart',
        ),
        [
          'PRESENTATION_IMPORTS_DATA: lib/features/football/presentation/views/list.dart -> package:the_game/features/football/data/football_service.dart',
        ],
      );
      expect(
        check(
          'lib/features/football/data/football_service.dart',
          '../presentation/views/list.dart',
        ),
        hasLength(1),
      );
    });

    test('features, games and the engine keep to themselves', () {
      expect(
        check(
          'lib/features/predictions/data/x.dart',
          'package:the_game/features/social/data/y.dart',
        ),
        hasLength(1),
      );
      expect(
        check(
          'lib/features/battles/games/mines/domain/x.dart',
          'package:the_game/features/battles/games/hex/domain/y.dart',
        ),
        contains(startsWith('GAME_IMPORTS_GAME')),
      );
      expect(
        check(
          'lib/features/battles/engine/data/x.dart',
          'package:the_game/features/battles/games/game_registry.dart',
        ),
        isEmpty,
      );
      expect(
        check(
          'lib/features/battles/engine/data/x.dart',
          'package:the_game/features/battles/games/hex/data/y.dart',
        ),
        contains(startsWith('ENGINE_IMPORTS_GAME')),
      );
    });

    test('only data and core/network use the generated client', () {
      expect(
        check(
          'lib/features/football/presentation/views/list.dart',
          'package:api_client/api_client.dart',
        ),
        contains(startsWith('API_CLIENT_OUTSIDE_DATA')),
      );
      expect(
        check(
          'lib/features/football/data/football_service.dart',
          'package:api_client/api_client.dart',
        ),
        isEmpty,
      );
    });
  });
}
