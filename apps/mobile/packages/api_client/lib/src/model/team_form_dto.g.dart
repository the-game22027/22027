// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_form_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TeamFormDtoCWProxy {
  TeamFormDto results(List<TeamFormDtoResultsEnum> results);

  TeamFormDto standing(TeamStandingDto? standing);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TeamFormDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TeamFormDto(...).copyWith(id: 12, name: "My name")
  /// ````
  TeamFormDto call({
    List<TeamFormDtoResultsEnum> results,
    TeamStandingDto? standing,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTeamFormDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTeamFormDto.copyWith.fieldName(...)`
class _$TeamFormDtoCWProxyImpl implements _$TeamFormDtoCWProxy {
  const _$TeamFormDtoCWProxyImpl(this._value);

  final TeamFormDto _value;

  @override
  TeamFormDto results(List<TeamFormDtoResultsEnum> results) =>
      this(results: results);

  @override
  TeamFormDto standing(TeamStandingDto? standing) => this(standing: standing);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TeamFormDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TeamFormDto(...).copyWith(id: 12, name: "My name")
  /// ````
  TeamFormDto call({
    Object? results = const $CopyWithPlaceholder(),
    Object? standing = const $CopyWithPlaceholder(),
  }) {
    return TeamFormDto(
      results: results == const $CopyWithPlaceholder()
          ? _value.results
          // ignore: cast_nullable_to_non_nullable
          : results as List<TeamFormDtoResultsEnum>,
      standing: standing == const $CopyWithPlaceholder()
          ? _value.standing
          // ignore: cast_nullable_to_non_nullable
          : standing as TeamStandingDto?,
    );
  }
}

extension $TeamFormDtoCopyWith on TeamFormDto {
  /// Returns a callable class that can be used as follows: `instanceOfTeamFormDto.copyWith(...)` or like so:`instanceOfTeamFormDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TeamFormDtoCWProxy get copyWith => _$TeamFormDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamFormDto _$TeamFormDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TeamFormDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['results', 'standing']);
      final val = TeamFormDto(
        results: $checkedConvert(
          'results',
          (v) => (v as List<dynamic>)
              .map(
                (e) => $enumDecode(
                  _$TeamFormDtoResultsEnumEnumMap,
                  e,
                  unknownValue: TeamFormDtoResultsEnum.unknownDefaultOpenApi,
                ),
              )
              .toList(),
        ),
        standing: $checkedConvert(
          'standing',
          (v) => v == null
              ? null
              : TeamStandingDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TeamFormDtoToJson(TeamFormDto instance) =>
    <String, dynamic>{
      'results': instance.results
          .map((e) => _$TeamFormDtoResultsEnumEnumMap[e]!)
          .toList(),
      'standing': instance.standing?.toJson(),
    };

const _$TeamFormDtoResultsEnumEnumMap = {
  TeamFormDtoResultsEnum.W: 'W',
  TeamFormDtoResultsEnum.D: 'D',
  TeamFormDtoResultsEnum.L: 'L',
  TeamFormDtoResultsEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
