// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_stat_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TeamStatDtoCWProxy {
  TeamStatDto away(num away);

  TeamStatDto home(num home);

  TeamStatDto key(String key);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TeamStatDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TeamStatDto(...).copyWith(id: 12, name: "My name")
  /// ````
  TeamStatDto call({num away, num home, String key});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTeamStatDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTeamStatDto.copyWith.fieldName(...)`
class _$TeamStatDtoCWProxyImpl implements _$TeamStatDtoCWProxy {
  const _$TeamStatDtoCWProxyImpl(this._value);

  final TeamStatDto _value;

  @override
  TeamStatDto away(num away) => this(away: away);

  @override
  TeamStatDto home(num home) => this(home: home);

  @override
  TeamStatDto key(String key) => this(key: key);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TeamStatDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TeamStatDto(...).copyWith(id: 12, name: "My name")
  /// ````
  TeamStatDto call({
    Object? away = const $CopyWithPlaceholder(),
    Object? home = const $CopyWithPlaceholder(),
    Object? key = const $CopyWithPlaceholder(),
  }) {
    return TeamStatDto(
      away: away == const $CopyWithPlaceholder()
          ? _value.away
          // ignore: cast_nullable_to_non_nullable
          : away as num,
      home: home == const $CopyWithPlaceholder()
          ? _value.home
          // ignore: cast_nullable_to_non_nullable
          : home as num,
      key: key == const $CopyWithPlaceholder()
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as String,
    );
  }
}

extension $TeamStatDtoCopyWith on TeamStatDto {
  /// Returns a callable class that can be used as follows: `instanceOfTeamStatDto.copyWith(...)` or like so:`instanceOfTeamStatDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TeamStatDtoCWProxy get copyWith => _$TeamStatDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamStatDto _$TeamStatDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TeamStatDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['away', 'home', 'key']);
      final val = TeamStatDto(
        away: $checkedConvert('away', (v) => v as num),
        home: $checkedConvert('home', (v) => v as num),
        key: $checkedConvert('key', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$TeamStatDtoToJson(TeamStatDto instance) =>
    <String, dynamic>{
      'away': instance.away,
      'home': instance.home,
      'key': instance.key,
    };
