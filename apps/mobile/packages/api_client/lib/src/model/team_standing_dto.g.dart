// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_standing_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TeamStandingDtoCWProxy {
  TeamStandingDto competitionName(String competitionName);

  TeamStandingDto playedGames(num playedGames);

  TeamStandingDto points(num points);

  TeamStandingDto position(num position);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TeamStandingDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TeamStandingDto(...).copyWith(id: 12, name: "My name")
  /// ````
  TeamStandingDto call({
    String competitionName,
    num playedGames,
    num points,
    num position,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTeamStandingDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTeamStandingDto.copyWith.fieldName(...)`
class _$TeamStandingDtoCWProxyImpl implements _$TeamStandingDtoCWProxy {
  const _$TeamStandingDtoCWProxyImpl(this._value);

  final TeamStandingDto _value;

  @override
  TeamStandingDto competitionName(String competitionName) =>
      this(competitionName: competitionName);

  @override
  TeamStandingDto playedGames(num playedGames) =>
      this(playedGames: playedGames);

  @override
  TeamStandingDto points(num points) => this(points: points);

  @override
  TeamStandingDto position(num position) => this(position: position);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TeamStandingDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TeamStandingDto(...).copyWith(id: 12, name: "My name")
  /// ````
  TeamStandingDto call({
    Object? competitionName = const $CopyWithPlaceholder(),
    Object? playedGames = const $CopyWithPlaceholder(),
    Object? points = const $CopyWithPlaceholder(),
    Object? position = const $CopyWithPlaceholder(),
  }) {
    return TeamStandingDto(
      competitionName: competitionName == const $CopyWithPlaceholder()
          ? _value.competitionName
          // ignore: cast_nullable_to_non_nullable
          : competitionName as String,
      playedGames: playedGames == const $CopyWithPlaceholder()
          ? _value.playedGames
          // ignore: cast_nullable_to_non_nullable
          : playedGames as num,
      points: points == const $CopyWithPlaceholder()
          ? _value.points
          // ignore: cast_nullable_to_non_nullable
          : points as num,
      position: position == const $CopyWithPlaceholder()
          ? _value.position
          // ignore: cast_nullable_to_non_nullable
          : position as num,
    );
  }
}

extension $TeamStandingDtoCopyWith on TeamStandingDto {
  /// Returns a callable class that can be used as follows: `instanceOfTeamStandingDto.copyWith(...)` or like so:`instanceOfTeamStandingDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TeamStandingDtoCWProxy get copyWith => _$TeamStandingDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamStandingDto _$TeamStandingDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TeamStandingDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'competitionName',
          'playedGames',
          'points',
          'position',
        ],
      );
      final val = TeamStandingDto(
        competitionName: $checkedConvert('competitionName', (v) => v as String),
        playedGames: $checkedConvert('playedGames', (v) => v as num),
        points: $checkedConvert('points', (v) => v as num),
        position: $checkedConvert('position', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$TeamStandingDtoToJson(TeamStandingDto instance) =>
    <String, dynamic>{
      'competitionName': instance.competitionName,
      'playedGames': instance.playedGames,
      'points': instance.points,
      'position': instance.position,
    };
