// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_battle_started_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoomBattleStartedDtoCWProxy {
  RoomBattleStartedDto battleId(String battleId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomBattleStartedDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomBattleStartedDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomBattleStartedDto call({String battleId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoomBattleStartedDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoomBattleStartedDto.copyWith.fieldName(...)`
class _$RoomBattleStartedDtoCWProxyImpl
    implements _$RoomBattleStartedDtoCWProxy {
  const _$RoomBattleStartedDtoCWProxyImpl(this._value);

  final RoomBattleStartedDto _value;

  @override
  RoomBattleStartedDto battleId(String battleId) => this(battleId: battleId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomBattleStartedDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomBattleStartedDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomBattleStartedDto call({Object? battleId = const $CopyWithPlaceholder()}) {
    return RoomBattleStartedDto(
      battleId: battleId == const $CopyWithPlaceholder()
          ? _value.battleId
          // ignore: cast_nullable_to_non_nullable
          : battleId as String,
    );
  }
}

extension $RoomBattleStartedDtoCopyWith on RoomBattleStartedDto {
  /// Returns a callable class that can be used as follows: `instanceOfRoomBattleStartedDto.copyWith(...)` or like so:`instanceOfRoomBattleStartedDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoomBattleStartedDtoCWProxy get copyWith =>
      _$RoomBattleStartedDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomBattleStartedDto _$RoomBattleStartedDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RoomBattleStartedDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['battleId']);
  final val = RoomBattleStartedDto(
    battleId: $checkedConvert('battleId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$RoomBattleStartedDtoToJson(
  RoomBattleStartedDto instance,
) => <String, dynamic>{'battleId': instance.battleId};
