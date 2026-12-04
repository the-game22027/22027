// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lineup_player_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LineupPlayerDtoCWProxy {
  LineupPlayerDto grid(LineupGridDto? grid);

  LineupPlayerDto name(String name);

  LineupPlayerDto playerId(String playerId);

  LineupPlayerDto position(String? position);

  LineupPlayerDto rating(num? rating);

  LineupPlayerDto shirtNumber(num? shirtNumber);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LineupPlayerDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LineupPlayerDto(...).copyWith(id: 12, name: "My name")
  /// ````
  LineupPlayerDto call({
    LineupGridDto? grid,
    String name,
    String playerId,
    String? position,
    num? rating,
    num? shirtNumber,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLineupPlayerDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLineupPlayerDto.copyWith.fieldName(...)`
class _$LineupPlayerDtoCWProxyImpl implements _$LineupPlayerDtoCWProxy {
  const _$LineupPlayerDtoCWProxyImpl(this._value);

  final LineupPlayerDto _value;

  @override
  LineupPlayerDto grid(LineupGridDto? grid) => this(grid: grid);

  @override
  LineupPlayerDto name(String name) => this(name: name);

  @override
  LineupPlayerDto playerId(String playerId) => this(playerId: playerId);

  @override
  LineupPlayerDto position(String? position) => this(position: position);

  @override
  LineupPlayerDto rating(num? rating) => this(rating: rating);

  @override
  LineupPlayerDto shirtNumber(num? shirtNumber) =>
      this(shirtNumber: shirtNumber);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LineupPlayerDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LineupPlayerDto(...).copyWith(id: 12, name: "My name")
  /// ````
  LineupPlayerDto call({
    Object? grid = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? playerId = const $CopyWithPlaceholder(),
    Object? position = const $CopyWithPlaceholder(),
    Object? rating = const $CopyWithPlaceholder(),
    Object? shirtNumber = const $CopyWithPlaceholder(),
  }) {
    return LineupPlayerDto(
      grid: grid == const $CopyWithPlaceholder()
          ? _value.grid
          // ignore: cast_nullable_to_non_nullable
          : grid as LineupGridDto?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      playerId: playerId == const $CopyWithPlaceholder()
          ? _value.playerId
          // ignore: cast_nullable_to_non_nullable
          : playerId as String,
      position: position == const $CopyWithPlaceholder()
          ? _value.position
          // ignore: cast_nullable_to_non_nullable
          : position as String?,
      rating: rating == const $CopyWithPlaceholder()
          ? _value.rating
          // ignore: cast_nullable_to_non_nullable
          : rating as num?,
      shirtNumber: shirtNumber == const $CopyWithPlaceholder()
          ? _value.shirtNumber
          // ignore: cast_nullable_to_non_nullable
          : shirtNumber as num?,
    );
  }
}

extension $LineupPlayerDtoCopyWith on LineupPlayerDto {
  /// Returns a callable class that can be used as follows: `instanceOfLineupPlayerDto.copyWith(...)` or like so:`instanceOfLineupPlayerDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LineupPlayerDtoCWProxy get copyWith => _$LineupPlayerDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LineupPlayerDto _$LineupPlayerDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LineupPlayerDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'grid',
          'name',
          'playerId',
          'position',
          'rating',
          'shirtNumber',
        ],
      );
      final val = LineupPlayerDto(
        grid: $checkedConvert(
          'grid',
          (v) => v == null
              ? null
              : LineupGridDto.fromJson(v as Map<String, dynamic>),
        ),
        name: $checkedConvert('name', (v) => v as String),
        playerId: $checkedConvert('playerId', (v) => v as String),
        position: $checkedConvert('position', (v) => v as String?),
        rating: $checkedConvert('rating', (v) => v as num?),
        shirtNumber: $checkedConvert('shirtNumber', (v) => v as num?),
      );
      return val;
    });

Map<String, dynamic> _$LineupPlayerDtoToJson(LineupPlayerDto instance) =>
    <String, dynamic>{
      'grid': instance.grid?.toJson(),
      'name': instance.name,
      'playerId': instance.playerId,
      'position': instance.position,
      'rating': instance.rating,
      'shirtNumber': instance.shirtNumber,
    };
