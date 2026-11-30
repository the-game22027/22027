import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/game_registry.dart';

/// Rounds are not one sealed type across games (ADR-0028), so the compiler cannot say a game
/// was forgotten; these checks do.
/// Games designed but whose module is not built yet (N12, N13). Each game's session removes its
/// own line in the PR that adds `<game>_module.dart` and its line in `game_registry.dart`.
const gameTypesWaitingForTheirModule = {GameType.radar, GameType.exclusive};

void main() {
  test('every known game type has exactly one module', () {
    for (final gameType in GameType.values) {
      final modules = gameModules.where(
        (module) => module.gameType == gameType,
      );
      expect(
        modules,
        hasLength(
          gameType == GameType.unknown ||
                  gameTypesWaitingForTheirModule.contains(gameType)
              ? 0
              : 1,
        ),
        reason: '$gameType',
      );
    }
  });

  // The reveal games (BUZZER, WHO_IS_PLAYER, CAREER) share one parser and so its event names.
  test('an event name is read by one parser only', () {
    final owners = <String, GameModule>{};
    for (final module in gameModules) {
      for (final eventName in module.eventNames) {
        final owner = owners.putIfAbsent(eventName, () => module);
        expect(
          identical(owner.parseEvent, module.parseEvent),
          isTrue,
          reason:
              '$eventName is parsed by both ${owner.gameType} and ${module.gameType}',
        );
      }
    }
  });
}
