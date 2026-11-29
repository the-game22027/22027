// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_battle_room_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$JoinBattleRoomDtoCWProxy {
  JoinBattleRoomDto code(String code);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `JoinBattleRoomDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// JoinBattleRoomDto(...).copyWith(id: 12, name: "My name")
  /// ````
  JoinBattleRoomDto call({String code});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfJoinBattleRoomDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfJoinBattleRoomDto.copyWith.fieldName(...)`
class _$JoinBattleRoomDtoCWProxyImpl implements _$JoinBattleRoomDtoCWProxy {
  const _$JoinBattleRoomDtoCWProxyImpl(this._value);

  final JoinBattleRoomDto _value;

  @override
  JoinBattleRoomDto code(String code) => this(code: code);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `JoinBattleRoomDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// JoinBattleRoomDto(...).copyWith(id: 12, name: "My name")
  /// ````
  JoinBattleRoomDto call({Object? code = const $CopyWithPlaceholder()}) {
    return JoinBattleRoomDto(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
    );
  }
}

extension $JoinBattleRoomDtoCopyWith on JoinBattleRoomDto {
  /// Returns a callable class that can be used as follows: `instanceOfJoinBattleRoomDto.copyWith(...)` or like so:`instanceOfJoinBattleRoomDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$JoinBattleRoomDtoCWProxy get copyWith =>
      _$JoinBattleRoomDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JoinBattleRoomDto _$JoinBattleRoomDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('JoinBattleRoomDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code']);
      final val = JoinBattleRoomDto(
        code: $checkedConvert('code', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$JoinBattleRoomDtoToJson(JoinBattleRoomDto instance) =>
    <String, dynamic>{'code': instance.code};
