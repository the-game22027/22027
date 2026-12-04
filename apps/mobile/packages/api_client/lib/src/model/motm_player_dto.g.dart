// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'motm_player_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MotmPlayerDtoCWProxy {
  MotmPlayerDto name(String name);

  MotmPlayerDto playerId(String playerId);

  MotmPlayerDto rating(num rating);

  MotmPlayerDto side(MotmPlayerDtoSideEnum side);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MotmPlayerDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MotmPlayerDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MotmPlayerDto call({
    String name,
    String playerId,
    num rating,
    MotmPlayerDtoSideEnum side,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMotmPlayerDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMotmPlayerDto.copyWith.fieldName(...)`
class _$MotmPlayerDtoCWProxyImpl implements _$MotmPlayerDtoCWProxy {
  const _$MotmPlayerDtoCWProxyImpl(this._value);

  final MotmPlayerDto _value;

  @override
  MotmPlayerDto name(String name) => this(name: name);

  @override
  MotmPlayerDto playerId(String playerId) => this(playerId: playerId);

  @override
  MotmPlayerDto rating(num rating) => this(rating: rating);

  @override
  MotmPlayerDto side(MotmPlayerDtoSideEnum side) => this(side: side);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MotmPlayerDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MotmPlayerDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MotmPlayerDto call({
    Object? name = const $CopyWithPlaceholder(),
    Object? playerId = const $CopyWithPlaceholder(),
    Object? rating = const $CopyWithPlaceholder(),
    Object? side = const $CopyWithPlaceholder(),
  }) {
    return MotmPlayerDto(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      playerId: playerId == const $CopyWithPlaceholder()
          ? _value.playerId
          // ignore: cast_nullable_to_non_nullable
          : playerId as String,
      rating: rating == const $CopyWithPlaceholder()
          ? _value.rating
          // ignore: cast_nullable_to_non_nullable
          : rating as num,
      side: side == const $CopyWithPlaceholder()
          ? _value.side
          // ignore: cast_nullable_to_non_nullable
          : side as MotmPlayerDtoSideEnum,
    );
  }
}

extension $MotmPlayerDtoCopyWith on MotmPlayerDto {
  /// Returns a callable class that can be used as follows: `instanceOfMotmPlayerDto.copyWith(...)` or like so:`instanceOfMotmPlayerDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MotmPlayerDtoCWProxy get copyWith => _$MotmPlayerDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MotmPlayerDto _$MotmPlayerDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MotmPlayerDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['name', 'playerId', 'rating', 'side'],
      );
      final val = MotmPlayerDto(
        name: $checkedConvert('name', (v) => v as String),
        playerId: $checkedConvert('playerId', (v) => v as String),
        rating: $checkedConvert('rating', (v) => v as num),
        side: $checkedConvert(
          'side',
          (v) => $enumDecode(
            _$MotmPlayerDtoSideEnumEnumMap,
            v,
            unknownValue: MotmPlayerDtoSideEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MotmPlayerDtoToJson(MotmPlayerDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'playerId': instance.playerId,
      'rating': instance.rating,
      'side': _$MotmPlayerDtoSideEnumEnumMap[instance.side]!,
    };

const _$MotmPlayerDtoSideEnumEnumMap = {
  MotmPlayerDtoSideEnum.HOME: 'HOME',
  MotmPlayerDtoSideEnum.AWAY: 'AWAY',
  MotmPlayerDtoSideEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
