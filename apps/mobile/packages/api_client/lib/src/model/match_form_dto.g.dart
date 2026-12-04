// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_form_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MatchFormDtoCWProxy {
  MatchFormDto away(TeamFormDto away);

  MatchFormDto home(TeamFormDto home);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MatchFormDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MatchFormDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MatchFormDto call({TeamFormDto away, TeamFormDto home});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMatchFormDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMatchFormDto.copyWith.fieldName(...)`
class _$MatchFormDtoCWProxyImpl implements _$MatchFormDtoCWProxy {
  const _$MatchFormDtoCWProxyImpl(this._value);

  final MatchFormDto _value;

  @override
  MatchFormDto away(TeamFormDto away) => this(away: away);

  @override
  MatchFormDto home(TeamFormDto home) => this(home: home);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MatchFormDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MatchFormDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MatchFormDto call({
    Object? away = const $CopyWithPlaceholder(),
    Object? home = const $CopyWithPlaceholder(),
  }) {
    return MatchFormDto(
      away: away == const $CopyWithPlaceholder()
          ? _value.away
          // ignore: cast_nullable_to_non_nullable
          : away as TeamFormDto,
      home: home == const $CopyWithPlaceholder()
          ? _value.home
          // ignore: cast_nullable_to_non_nullable
          : home as TeamFormDto,
    );
  }
}

extension $MatchFormDtoCopyWith on MatchFormDto {
  /// Returns a callable class that can be used as follows: `instanceOfMatchFormDto.copyWith(...)` or like so:`instanceOfMatchFormDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MatchFormDtoCWProxy get copyWith => _$MatchFormDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MatchFormDto _$MatchFormDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MatchFormDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['away', 'home']);
      final val = MatchFormDto(
        away: $checkedConvert(
          'away',
          (v) => TeamFormDto.fromJson(v as Map<String, dynamic>),
        ),
        home: $checkedConvert(
          'home',
          (v) => TeamFormDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MatchFormDtoToJson(MatchFormDto instance) =>
    <String, dynamic>{
      'away': instance.away.toJson(),
      'home': instance.home.toJson(),
    };
