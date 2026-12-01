import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_card.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_tile.dart';

/// `{ label }` or `{ number }`: a fact's value in the viewer's language (`WEBSOCKET.md` §4.3).
RadarValue readRadarValue(JsonObjectReader value) =>
    value.json.containsKey('number')
    ? RadarValue.number(value.readInt('number'))
    : RadarValue.label(value.readString('label'));

/// `{ entity, facts: [{ axis, value }] }`.
RadarCard readRadarCard(JsonObjectReader card) => RadarCard(
  entity: readEntityRef(card.readObject('entity')),
  facts: [
    for (final fact in card.readObjectList('facts'))
      RadarFact(
        axis: findRadarAxisByCode(fact.readString('axis')),
        value: readRadarValue(fact.readObject('value')),
      ),
  ],
);

List<RadarCard> readRadarCards(JsonObjectReader data, String key) => [
  for (final card in data.readObjectList(key)) readRadarCard(card),
];

/// The axis of a tile; a rival's tile may come without it, then its place in the row says which.
RadarTile readRadarTile(JsonObjectReader tile, int index) => RadarTile(
  axis: switch (tile.readOptionalString('axis')) {
    final code? => findRadarAxisByCode(code),
    null =>
      index < defaultRadarAxes.length
          ? defaultRadarAxes[index]
          : RadarAxis.unknown,
  },
  state: switch (tile.readString('state')) {
    'HIT' => RadarTileState.hit,
    'NEAR' => RadarTileState.near,
    _ => RadarTileState.miss,
  },
  arrow: switch (tile.readOptionalString('arrow')) {
    'UP' => RadarArrow.up,
    'DOWN' => RadarArrow.down,
    _ => null,
  },
  value: switch (tile.readOptionalObject('value')) {
    final value? => readRadarValue(value),
    null => null,
  },
);

/// One reading: your own has `entity` and values, the rival's has colours only. [guessNo] and
/// [participantId] are used when the object does not carry them (a snapshot or reveal row).
RadarGuess readRadarGuess(
  JsonObjectReader guess, {
  String? participantId,
  int? guessNo,
}) => RadarGuess(
  participantId: guess.readOptionalString('participantId') ?? participantId!,
  guessNo: guess.readOptionalInt('guessNo') ?? guessNo!,
  entity: switch (guess.readOptionalObject('entity')) {
    final entity? => readEntityRef(entity),
    null => null,
  },
  tiles: guess.json.containsKey('tiles')
      ? [
          for (final (index, tile) in guess.readObjectList('tiles').indexed)
            readRadarTile(tile, index),
        ]
      : const [],
);
