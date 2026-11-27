import 'package:flutter_test/flutter_test.dart';

import 'folder_rule_allowlist.dart';
import 'folder_rules.dart';

/// The fixed `domain/`, `data/`, `presentation/` folders of ADR-0028. Files from before the
/// rule sit in [folderRuleAllowlist], which may only shrink.
void main() {
  final violations = findAllFolderRuleViolations();

  test('every feature file sits in its layer folder', () {
    final added = [
      for (final violation in violations)
        if (!folderRuleAllowlist.contains(violation)) violation,
    ];
    expect(added, isEmpty, reason: 'See apps/mobile/README.md, Code layout.');
  });

  test('the allowlist holds only violations that still exist', () {
    final fixed = [
      for (final allowed in folderRuleAllowlist)
        if (!violations.contains(allowed)) allowed,
    ];
    expect(
      fixed,
      isEmpty,
      reason: 'Remove these from folder_rule_allowlist.dart.',
    );
  });

  group('the rules themselves', () {
    test('a feature holds its three layers and its composition root', () {
      for (final path in [
        'lib/features/football/domain/models/match.dart',
        'lib/features/football/data/services/football_service.dart',
        'lib/features/football/presentation/view_models/list.dart',
        'lib/features/football/football_providers.dart',
        'lib/features/football/football_routes.dart',
        'lib/features/battles/battles_routes.dart',
        'lib/features/battles/games/high_press/domain/events/turn.dart',
        'lib/features/battles/games/shared/domain/models/shown_answer.dart',
        'lib/features/battles/games/game_registry.dart',
        'lib/features/battles/engine/data/services/socket.dart',
        'lib/features/battles/arena/presentation/views/play_home_screen.dart',
      ]) {
        expect(findFolderRuleViolations(path), isEmpty, reason: path);
      }
    });

    test('anything else breaks a rule', () {
      expect(
        findFolderRuleViolations('lib/features/football/application/x.dart'),
        contains(startsWith('FOLDER_OUTSIDE_LAYERS')),
      );
      expect(
        findFolderRuleViolations('lib/features/football/data/x.dart'),
        contains(startsWith('FILE_DIRECTLY_IN_LAYER')),
      );
      expect(
        findFolderRuleViolations('lib/features/football/domain/utils/x.dart'),
        contains(startsWith('FOLDER_NOT_ALLOWED_IN_domain')),
      );
      expect(
        findFolderRuleViolations('lib/features/football/helpers.dart'),
        contains(startsWith('FILE_OUTSIDE_LAYERS')),
      );
      expect(
        findFolderRuleViolations(
          'lib/features/battles/data/battle_events.dart',
        ),
        contains(startsWith('NOT_IN_A_MODULE')),
      );
    });
  });
}
