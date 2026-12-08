// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_battle_room_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateBattleRoomDtoCWProxy {
  CreateBattleRoomDto gameType(CreateBattleRoomDtoGameTypeEnum gameType);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateBattleRoomDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateBattleRoomDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateBattleRoomDto call({CreateBattleRoomDtoGameTypeEnum gameType});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateBattleRoomDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateBattleRoomDto.copyWith.fieldName(...)`
class _$CreateBattleRoomDtoCWProxyImpl implements _$CreateBattleRoomDtoCWProxy {
  const _$CreateBattleRoomDtoCWProxyImpl(this._value);

  final CreateBattleRoomDto _value;

  @override
  CreateBattleRoomDto gameType(CreateBattleRoomDtoGameTypeEnum gameType) =>
      this(gameType: gameType);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateBattleRoomDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateBattleRoomDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateBattleRoomDto call({Object? gameType = const $CopyWithPlaceholder()}) {
    return CreateBattleRoomDto(
      gameType: gameType == const $CopyWithPlaceholder()
          ? _value.gameType
          // ignore: cast_nullable_to_non_nullable
          : gameType as CreateBattleRoomDtoGameTypeEnum,
    );
  }
}

extension $CreateBattleRoomDtoCopyWith on CreateBattleRoomDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateBattleRoomDto.copyWith(...)` or like so:`instanceOfCreateBattleRoomDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateBattleRoomDtoCWProxy get copyWith =>
      _$CreateBattleRoomDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateBattleRoomDto _$CreateBattleRoomDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateBattleRoomDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['gameType']);
      final val = CreateBattleRoomDto(
        gameType: $checkedConvert(
          'gameType',
          (v) => $enumDecode(
            _$CreateBattleRoomDtoGameTypeEnumEnumMap,
            v,
            unknownValue: CreateBattleRoomDtoGameTypeEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreateBattleRoomDtoToJson(
  CreateBattleRoomDto instance,
) => <String, dynamic>{
  'gameType': _$CreateBattleRoomDtoGameTypeEnumEnumMap[instance.gameType]!,
};

const _$CreateBattleRoomDtoGameTypeEnumEnumMap = {
  CreateBattleRoomDtoGameTypeEnum.BUZZER: 'BUZZER',
  CreateBattleRoomDtoGameTypeEnum.CAREER: 'CAREER',
  CreateBattleRoomDtoGameTypeEnum.WHO_IS_PLAYER: 'WHO_IS_PLAYER',
  CreateBattleRoomDtoGameTypeEnum.GRID: 'GRID',
  CreateBattleRoomDtoGameTypeEnum.MINES: 'MINES',
  CreateBattleRoomDtoGameTypeEnum.AUCTION: 'AUCTION',
  CreateBattleRoomDtoGameTypeEnum.VAULT: 'VAULT',
  CreateBattleRoomDtoGameTypeEnum.HEX: 'HEX',
  CreateBattleRoomDtoGameTypeEnum.LINEUP: 'LINEUP',
  CreateBattleRoomDtoGameTypeEnum.ONE_TWO: 'ONE_TWO',
  CreateBattleRoomDtoGameTypeEnum.BRIDGE: 'BRIDGE',
  CreateBattleRoomDtoGameTypeEnum.THREAD: 'THREAD',
  CreateBattleRoomDtoGameTypeEnum.IMPOSTER: 'IMPOSTER',
  CreateBattleRoomDtoGameTypeEnum.HIGH_PRESS: 'HIGH_PRESS',
  CreateBattleRoomDtoGameTypeEnum.RADAR: 'RADAR',
  CreateBattleRoomDtoGameTypeEnum.EXCLUSIVE: 'EXCLUSIVE',
  CreateBattleRoomDtoGameTypeEnum.WHO_HOLDS: 'WHO_HOLDS',
  CreateBattleRoomDtoGameTypeEnum.FORGED: 'FORGED',
  CreateBattleRoomDtoGameTypeEnum.SIEGE: 'SIEGE',
  CreateBattleRoomDtoGameTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
