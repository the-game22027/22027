import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_parser.dart';
import 'package:the_game/features/battles/games/radar/domain/events/radar_events.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_tile.dart';

import '../../support/battle_fixtures.dart';
import 'radar_payloads.dart';

void main() {
  T parse<T>(String type, Map<String, Object?> data) =>
      parseBattleServerEvent(type, battleEnvelope(type, 3, data)) as T;

  test('RADAR is a known game type', () {
    expect(findGameTypeByCode('RADAR'), GameType.radar);
    expect(convertGameTypeToCode(GameType.radar), 'RADAR');
  });

  test(
    'round:start reads your deal with its six facts, the axes and the clock',
    () {
      final started = parse<RadarRoundStarted>(
        'round:start',
        radarRoundStart(),
      );

      expect(started.cards.map((card) => card.entity.name), [
        'كافو',
        'نوير',
        'ميسي',
      ]);
      expect(started.cards.first.valueOf(RadarAxis.nation)?.text, 'السنغال');
      expect(started.cards.first.valueOf(RadarAxis.born)?.number, 1992);
      expect(started.cards.first.valueOf(RadarAxis.worldCup)?.label, 'شارك');
      expect(started.axes, defaultRadarAxes);
      expect(started.maxGuesses, 8);
      expect(started.scoutsLeft, 1);
      expect(started.hideDeadlineAt, DateTime.utc(2026, 11, 12, 10, 0, 10));
    },
  );

  test('radar:hidden says who hid, never which card', () {
    final hid = parse<RadarPlayerHid>('radar:hidden', radarHidden('p-bot'));

    expect(hid.participantId, 'p-bot');
    expect(hid.isAuto, isFalse);
    expect(
      parse<RadarPlayerHid>(
        'radar:hidden',
        radarHidden('p-human', auto: true),
      ).isAuto,
      isTrue,
    );
  });

  test('radar:hunt carries the hunt clock and the card you hid', () {
    final hunt = parse<RadarHuntStarted>('radar:hunt', radarHunt());

    expect(hunt.huntDeadlineAt, DateTime.utc(2026, 11, 12, 10, 1, 25));
    expect(hunt.hidden?.entity.name, 'نوير');
    expect(
      parse<RadarHuntStarted>(
        'radar:hunt',
        radarHunt(withHidden: false),
      ).hidden,
      isNull,
    );
  });

  test('your own reading has the name, the values and the arrow', () {
    final read = parse<RadarReadingReceived>('radar:read', radarReadOwn());
    final tiles = read.guess.tiles;

    expect(read.guess.entity?.name, 'دروجبا');
    expect(read.guess.guessNo, 1);
    expect(tiles.map((tile) => tile.state), [
      RadarTileState.near,
      RadarTileState.hit,
      RadarTileState.miss,
      RadarTileState.hit,
      RadarTileState.hit,
      RadarTileState.hit,
    ]);
    expect(tiles[2].arrow, RadarArrow.up);
    expect(tiles[2].value?.number, 6);
    expect(tiles[0].value?.label, 'قيمة');
  });

  test('the rival\'s reading is colours only: no name, no value, no arrow', () {
    final read = parse<RadarReadingReceived>('radar:read', radarReadRival());

    expect(read.guess.participantId, 'p-bot');
    expect(read.guess.entity, isNull);
    expect(read.guess.tiles, hasLength(6));
    expect(read.guess.tiles.every((tile) => tile.value == null), isTrue);
    expect(read.guess.tiles.every((tile) => tile.arrow == null), isTrue);
  });

  test('a tile without its axis takes it from its place in the row', () {
    final data = radarReadRival();
    for (final tile in data['tiles']! as List) {
      (tile as Map<String, Object?>).remove('axis');
    }
    final read = parse<RadarReadingReceived>('radar:read', data);

    expect(read.guess.tiles.map((tile) => tile.axis), defaultRadarAxes);
  });
}
