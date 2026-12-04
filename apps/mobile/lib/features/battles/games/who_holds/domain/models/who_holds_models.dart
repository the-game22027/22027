import 'package:freezed_annotation/freezed_annotation.dart';

part 'who_holds_models.freezed.dart';

/// Phase of a `WHO_HOLDS` open-ended room round (`08` §24.2).
enum WhoHoldsPhase { picking, playing, ended }

/// Per-seat status inside a `WHO_HOLDS` round (`08` §24.2).
enum WhoHoldsSeatState { picking, choosing, ready, onTable, left }

/// The seven tile slots on a card, in fixed artboard order (`08` §24.1).
enum WhoHoldsTileAxis {
  nation,
  position,
  born,
  ucl,
  worldCup,
  ballonDor,
  hiddenCondition,
  unknown,
}

const defaultWhoHoldsAxes = <WhoHoldsTileAxis>[
  WhoHoldsTileAxis.nation,
  WhoHoldsTileAxis.position,
  WhoHoldsTileAxis.born,
  WhoHoldsTileAxis.ucl,
  WhoHoldsTileAxis.worldCup,
  WhoHoldsTileAxis.ballonDor,
  WhoHoldsTileAxis.hiddenCondition,
];

WhoHoldsTileAxis findWhoHoldsAxisByCode(String code) => switch (code) {
  'NATION' => WhoHoldsTileAxis.nation,
  'POSITION' => WhoHoldsTileAxis.position,
  'BORN' => WhoHoldsTileAxis.born,
  'UCL' => WhoHoldsTileAxis.ucl,
  'WORLD_CUP' => WhoHoldsTileAxis.worldCup,
  'BALLON_DOR' => WhoHoldsTileAxis.ballonDor,
  'HIDDEN_CONDITION' => WhoHoldsTileAxis.hiddenCondition,
  _ => WhoHoldsTileAxis.unknown,
};

WhoHoldsPhase findWhoHoldsPhaseByCode(String code) => switch (code) {
  'PLAYING' => WhoHoldsPhase.playing,
  'ENDED' => WhoHoldsPhase.ended,
  _ => WhoHoldsPhase.picking,
};

WhoHoldsSeatState findWhoHoldsSeatStateByCode(String code) => switch (code) {
  'CHOOSING' => WhoHoldsSeatState.choosing,
  'READY' => WhoHoldsSeatState.ready,
  'ON_TABLE' => WhoHoldsSeatState.onTable,
  'LEFT' => WhoHoldsSeatState.left,
  _ => WhoHoldsSeatState.picking,
};

@freezed
abstract class WhoHoldsCondition with _$WhoHoldsCondition {
  const factory WhoHoldsCondition({
    required String id,
    required String kind,
    required String label,
  }) = _WhoHoldsCondition;
}

@freezed
abstract class WhoHoldsTileValue with _$WhoHoldsTileValue {
  const WhoHoldsTileValue._();

  const factory WhoHoldsTileValue({String? label, int? number}) =
      _WhoHoldsTileValue;

  bool get isNumeric => number != null;
  String get displayText => number != null ? '$number' : (label ?? '');
}

@freezed
abstract class WhoHoldsTile with _$WhoHoldsTile {
  const factory WhoHoldsTile({
    required WhoHoldsTileAxis axis,
    required bool isOpen,
    WhoHoldsTileValue? value,
  }) = _WhoHoldsTile;
}

@freezed
abstract class WhoHoldsCard with _$WhoHoldsCard {
  const WhoHoldsCard._();

  const factory WhoHoldsCard({
    required String participantId,
    required int cardNo,
    required WhoHoldsCondition shown,
    required List<WhoHoldsTile> tiles,
    @Default(false) bool isAuto,
    String? entityName,
    WhoHoldsCondition? hidden,
  }) = _WhoHoldsCard;

  int get openCount => tiles.where((tile) => tile.isOpen).length;
}

@freezed
abstract class WhoHoldsMyCard with _$WhoHoldsMyCard {
  const WhoHoldsMyCard._();

  const factory WhoHoldsMyCard({
    int? cardNo,
    required String entityName,
    @Default(<WhoHoldsTile>[]) List<WhoHoldsTile> facts,
    @Default(<WhoHoldsCondition>[]) List<WhoHoldsCondition> conditions,
    WhoHoldsCondition? shown,
    WhoHoldsCondition? hidden,
    @Default(<WhoHoldsTile>[]) List<WhoHoldsTile> tiles,
    @Default(false) bool isAuto,
  }) = _WhoHoldsMyCard;

  int get openCount => tiles.where((tile) => tile.isOpen).length;
}

@freezed
abstract class WhoHoldsPendingConditions with _$WhoHoldsPendingConditions {
  const factory WhoHoldsPendingConditions({
    required List<WhoHoldsCondition> conditions,
    required int broader,
    required DateTime deadlineAt,
    @Default(false) bool isRepick,
  }) = _WhoHoldsPendingConditions;
}

@freezed
abstract class WhoHoldsSeat with _$WhoHoldsSeat {
  const factory WhoHoldsSeat({
    required String participantId,
    @Default(WhoHoldsSeatState.picking) WhoHoldsSeatState state,
    @Default(0) int stars,
    @Default(0) int count,
  }) = _WhoHoldsSeat;
}
