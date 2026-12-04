// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_lineup_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TeamLineupDtoCWProxy {
  TeamLineupDto bench(List<LineupPlayerDto> bench);

  TeamLineupDto formation(String? formation);

  TeamLineupDto side(TeamLineupDtoSideEnum side);

  TeamLineupDto starters(List<LineupPlayerDto> starters);

  TeamLineupDto teamId(String teamId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TeamLineupDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TeamLineupDto(...).copyWith(id: 12, name: "My name")
  /// ````
  TeamLineupDto call({
    List<LineupPlayerDto> bench,
    String? formation,
    TeamLineupDtoSideEnum side,
    List<LineupPlayerDto> starters,
    String teamId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTeamLineupDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTeamLineupDto.copyWith.fieldName(...)`
class _$TeamLineupDtoCWProxyImpl implements _$TeamLineupDtoCWProxy {
  const _$TeamLineupDtoCWProxyImpl(this._value);

  final TeamLineupDto _value;

  @override
  TeamLineupDto bench(List<LineupPlayerDto> bench) => this(bench: bench);

  @override
  TeamLineupDto formation(String? formation) => this(formation: formation);

  @override
  TeamLineupDto side(TeamLineupDtoSideEnum side) => this(side: side);

  @override
  TeamLineupDto starters(List<LineupPlayerDto> starters) =>
      this(starters: starters);

  @override
  TeamLineupDto teamId(String teamId) => this(teamId: teamId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TeamLineupDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TeamLineupDto(...).copyWith(id: 12, name: "My name")
  /// ````
  TeamLineupDto call({
    Object? bench = const $CopyWithPlaceholder(),
    Object? formation = const $CopyWithPlaceholder(),
    Object? side = const $CopyWithPlaceholder(),
    Object? starters = const $CopyWithPlaceholder(),
    Object? teamId = const $CopyWithPlaceholder(),
  }) {
    return TeamLineupDto(
      bench: bench == const $CopyWithPlaceholder()
          ? _value.bench
          // ignore: cast_nullable_to_non_nullable
          : bench as List<LineupPlayerDto>,
      formation: formation == const $CopyWithPlaceholder()
          ? _value.formation
          // ignore: cast_nullable_to_non_nullable
          : formation as String?,
      side: side == const $CopyWithPlaceholder()
          ? _value.side
          // ignore: cast_nullable_to_non_nullable
          : side as TeamLineupDtoSideEnum,
      starters: starters == const $CopyWithPlaceholder()
          ? _value.starters
          // ignore: cast_nullable_to_non_nullable
          : starters as List<LineupPlayerDto>,
      teamId: teamId == const $CopyWithPlaceholder()
          ? _value.teamId
          // ignore: cast_nullable_to_non_nullable
          : teamId as String,
    );
  }
}

extension $TeamLineupDtoCopyWith on TeamLineupDto {
  /// Returns a callable class that can be used as follows: `instanceOfTeamLineupDto.copyWith(...)` or like so:`instanceOfTeamLineupDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TeamLineupDtoCWProxy get copyWith => _$TeamLineupDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamLineupDto _$TeamLineupDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TeamLineupDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'bench',
          'formation',
          'side',
          'starters',
          'teamId',
        ],
      );
      final val = TeamLineupDto(
        bench: $checkedConvert(
          'bench',
          (v) => (v as List<dynamic>)
              .map((e) => LineupPlayerDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        formation: $checkedConvert('formation', (v) => v as String?),
        side: $checkedConvert(
          'side',
          (v) => $enumDecode(
            _$TeamLineupDtoSideEnumEnumMap,
            v,
            unknownValue: TeamLineupDtoSideEnum.unknownDefaultOpenApi,
          ),
        ),
        starters: $checkedConvert(
          'starters',
          (v) => (v as List<dynamic>)
              .map((e) => LineupPlayerDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        teamId: $checkedConvert('teamId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$TeamLineupDtoToJson(TeamLineupDto instance) =>
    <String, dynamic>{
      'bench': instance.bench.map((e) => e.toJson()).toList(),
      'formation': instance.formation,
      'side': _$TeamLineupDtoSideEnumEnumMap[instance.side]!,
      'starters': instance.starters.map((e) => e.toJson()).toList(),
      'teamId': instance.teamId,
    };

const _$TeamLineupDtoSideEnumEnumMap = {
  TeamLineupDtoSideEnum.HOME: 'HOME',
  TeamLineupDtoSideEnum.AWAY: 'AWAY',
  TeamLineupDtoSideEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
