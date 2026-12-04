// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lineup_grid_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LineupGridDtoCWProxy {
  LineupGridDto column(num column);

  LineupGridDto row(num row);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LineupGridDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LineupGridDto(...).copyWith(id: 12, name: "My name")
  /// ````
  LineupGridDto call({num column, num row});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLineupGridDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLineupGridDto.copyWith.fieldName(...)`
class _$LineupGridDtoCWProxyImpl implements _$LineupGridDtoCWProxy {
  const _$LineupGridDtoCWProxyImpl(this._value);

  final LineupGridDto _value;

  @override
  LineupGridDto column(num column) => this(column: column);

  @override
  LineupGridDto row(num row) => this(row: row);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LineupGridDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LineupGridDto(...).copyWith(id: 12, name: "My name")
  /// ````
  LineupGridDto call({
    Object? column = const $CopyWithPlaceholder(),
    Object? row = const $CopyWithPlaceholder(),
  }) {
    return LineupGridDto(
      column: column == const $CopyWithPlaceholder()
          ? _value.column
          // ignore: cast_nullable_to_non_nullable
          : column as num,
      row: row == const $CopyWithPlaceholder()
          ? _value.row
          // ignore: cast_nullable_to_non_nullable
          : row as num,
    );
  }
}

extension $LineupGridDtoCopyWith on LineupGridDto {
  /// Returns a callable class that can be used as follows: `instanceOfLineupGridDto.copyWith(...)` or like so:`instanceOfLineupGridDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LineupGridDtoCWProxy get copyWith => _$LineupGridDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LineupGridDto _$LineupGridDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LineupGridDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['column', 'row']);
      final val = LineupGridDto(
        column: $checkedConvert('column', (v) => v as num),
        row: $checkedConvert('row', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$LineupGridDtoToJson(LineupGridDto instance) =>
    <String, dynamic>{'column': instance.column, 'row': instance.row};
