import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/features/battles/games/siege/data/parsers/siege_snapshot_reader.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_cell.dart';

void main() {
  test(
    'names the first mover from the bottom-right start cell, not the turn',
    () {
      final paths = {
        'p-second': const [
          SiegeCoord(row: 0, col: 0),
          SiegeCoord(row: 0, col: 1),
        ],
        'p-first': const [
          SiegeCoord(row: 4, col: 4),
          SiegeCoord(row: 3, col: 4),
        ],
      };
      expect(findSiegeFirstMoverByStartCell(paths, 5), 'p-first');
    },
  );

  test('returns null when no path starts on the bottom-right corner', () {
    expect(findSiegeFirstMoverByStartCell(const {}, 5), isNull);
  });
}
