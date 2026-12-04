import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_reader.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';

WhoHoldsTileValue readWhoHoldsTileValue(JsonObjectReader json) =>
    WhoHoldsTileValue(
      label: json.readOptionalString('label'),
      number: json.readOptionalInt('number'),
    );

WhoHoldsTile readWhoHoldsTile(JsonObjectReader json) {
  final valueObj = json.readOptionalObject('value');
  return WhoHoldsTile(
    axis: findWhoHoldsAxisByCode(json.readString('axis')),
    isOpen: json.readOptionalBool('open') ?? false,
    value: valueObj == null ? null : readWhoHoldsTileValue(valueObj),
  );
}

WhoHoldsCard readWhoHoldsCard(JsonObjectReader json) {
  final entity = json.readOptionalObject('entity');
  final hidden = json.readOptionalObject('hidden');
  return WhoHoldsCard(
    participantId: json.readString('participantId'),
    cardNo: json.readInt('cardNo'),
    shown: readWhoHoldsCondition(json.readObject('shown')),
    tiles: [
      for (final tile in json.readObjectList('tiles')) readWhoHoldsTile(tile),
    ],
    isAuto: json.readOptionalBool('auto') ?? false,
    entityName: entity?.readString('name'),
    hidden: hidden == null ? null : readWhoHoldsCondition(hidden),
  );
}

WhoHoldsMyCard readWhoHoldsMyCard(JsonObjectReader json) {
  final shown = json.readOptionalObject('shown');
  final hidden = json.readOptionalObject('hidden');
  return WhoHoldsMyCard(
    cardNo: json.readOptionalInt('cardNo'),
    entityName: json.readObject('entity').readString('name'),
    facts: [
      if (json.json.containsKey('facts'))
        for (final fact in json.readObjectList('facts'))
          WhoHoldsTile(
            axis: findWhoHoldsAxisByCode(fact.readString('axis')),
            isOpen: false,
            value: readWhoHoldsTileValue(fact.readObject('value')),
          ),
    ],
    conditions: [
      if (json.json.containsKey('conditions'))
        for (final cond in json.readObjectList('conditions'))
          readWhoHoldsCondition(cond),
    ],
    shown: shown == null ? null : readWhoHoldsCondition(shown),
    hidden: hidden == null ? null : readWhoHoldsCondition(hidden),
    tiles: [
      if (json.json.containsKey('tiles'))
        for (final tile in json.readObjectList('tiles')) readWhoHoldsTile(tile),
    ],
    isAuto: json.readOptionalBool('auto') ?? false,
  );
}

WhoHoldsPendingConditions readWhoHoldsPendingConditions(
  JsonObjectReader json,
) => WhoHoldsPendingConditions(
  conditions: [
    for (final cond in json.readObjectList('conditions'))
      readWhoHoldsCondition(cond),
  ],
  broader: json.readInt('broader'),
  deadlineAt: json.readTimestamp('deadlineAt'),
  isRepick: json.readOptionalBool('repick') ?? false,
);

WhoHoldsSeat readWhoHoldsSeat(JsonObjectReader json) => WhoHoldsSeat(
  participantId: json.readString('participantId'),
  state: findWhoHoldsSeatStateByCode(json.readString('state')),
  stars: json.readOptionalInt('stars') ?? 0,
  count: json.readOptionalInt('count') ?? 0,
);
