// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_lineups_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MatchLineupsDtoCWProxy {
  MatchLineupsDto items(List<TeamLineupDto> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MatchLineupsDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MatchLineupsDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MatchLineupsDto call({List<TeamLineupDto> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMatchLineupsDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMatchLineupsDto.copyWith.fieldName(...)`
class _$MatchLineupsDtoCWProxyImpl implements _$MatchLineupsDtoCWProxy {
  const _$MatchLineupsDtoCWProxyImpl(this._value);

  final MatchLineupsDto _value;

  @override
  MatchLineupsDto items(List<TeamLineupDto> items) => this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MatchLineupsDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MatchLineupsDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MatchLineupsDto call({Object? items = const $CopyWithPlaceholder()}) {
    return MatchLineupsDto(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<TeamLineupDto>,
    );
  }
}

extension $MatchLineupsDtoCopyWith on MatchLineupsDto {
  /// Returns a callable class that can be used as follows: `instanceOfMatchLineupsDto.copyWith(...)` or like so:`instanceOfMatchLineupsDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MatchLineupsDtoCWProxy get copyWith => _$MatchLineupsDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MatchLineupsDto _$MatchLineupsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MatchLineupsDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = MatchLineupsDto(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => TeamLineupDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MatchLineupsDtoToJson(MatchLineupsDto instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
