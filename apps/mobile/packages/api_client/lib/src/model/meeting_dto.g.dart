// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meeting_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeetingDtoCWProxy {
  MeetingDto awayScore(num awayScore);

  MeetingDto awayTeamName(String awayTeamName);

  MeetingDto competitionName(String? competitionName);

  MeetingDto homeScore(num homeScore);

  MeetingDto homeTeamName(String homeTeamName);

  MeetingDto kickoffAt(String kickoffAt);

  MeetingDto winner(MeetingDtoWinnerEnum? winner);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MeetingDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MeetingDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MeetingDto call({
    num awayScore,
    String awayTeamName,
    String? competitionName,
    num homeScore,
    String homeTeamName,
    String kickoffAt,
    MeetingDtoWinnerEnum? winner,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMeetingDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMeetingDto.copyWith.fieldName(...)`
class _$MeetingDtoCWProxyImpl implements _$MeetingDtoCWProxy {
  const _$MeetingDtoCWProxyImpl(this._value);

  final MeetingDto _value;

  @override
  MeetingDto awayScore(num awayScore) => this(awayScore: awayScore);

  @override
  MeetingDto awayTeamName(String awayTeamName) =>
      this(awayTeamName: awayTeamName);

  @override
  MeetingDto competitionName(String? competitionName) =>
      this(competitionName: competitionName);

  @override
  MeetingDto homeScore(num homeScore) => this(homeScore: homeScore);

  @override
  MeetingDto homeTeamName(String homeTeamName) =>
      this(homeTeamName: homeTeamName);

  @override
  MeetingDto kickoffAt(String kickoffAt) => this(kickoffAt: kickoffAt);

  @override
  MeetingDto winner(MeetingDtoWinnerEnum? winner) => this(winner: winner);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MeetingDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MeetingDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MeetingDto call({
    Object? awayScore = const $CopyWithPlaceholder(),
    Object? awayTeamName = const $CopyWithPlaceholder(),
    Object? competitionName = const $CopyWithPlaceholder(),
    Object? homeScore = const $CopyWithPlaceholder(),
    Object? homeTeamName = const $CopyWithPlaceholder(),
    Object? kickoffAt = const $CopyWithPlaceholder(),
    Object? winner = const $CopyWithPlaceholder(),
  }) {
    return MeetingDto(
      awayScore: awayScore == const $CopyWithPlaceholder()
          ? _value.awayScore
          // ignore: cast_nullable_to_non_nullable
          : awayScore as num,
      awayTeamName: awayTeamName == const $CopyWithPlaceholder()
          ? _value.awayTeamName
          // ignore: cast_nullable_to_non_nullable
          : awayTeamName as String,
      competitionName: competitionName == const $CopyWithPlaceholder()
          ? _value.competitionName
          // ignore: cast_nullable_to_non_nullable
          : competitionName as String?,
      homeScore: homeScore == const $CopyWithPlaceholder()
          ? _value.homeScore
          // ignore: cast_nullable_to_non_nullable
          : homeScore as num,
      homeTeamName: homeTeamName == const $CopyWithPlaceholder()
          ? _value.homeTeamName
          // ignore: cast_nullable_to_non_nullable
          : homeTeamName as String,
      kickoffAt: kickoffAt == const $CopyWithPlaceholder()
          ? _value.kickoffAt
          // ignore: cast_nullable_to_non_nullable
          : kickoffAt as String,
      winner: winner == const $CopyWithPlaceholder()
          ? _value.winner
          // ignore: cast_nullable_to_non_nullable
          : winner as MeetingDtoWinnerEnum?,
    );
  }
}

extension $MeetingDtoCopyWith on MeetingDto {
  /// Returns a callable class that can be used as follows: `instanceOfMeetingDto.copyWith(...)` or like so:`instanceOfMeetingDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeetingDtoCWProxy get copyWith => _$MeetingDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeetingDto _$MeetingDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'MeetingDto',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'awayScore',
        'awayTeamName',
        'competitionName',
        'homeScore',
        'homeTeamName',
        'kickoffAt',
        'winner',
      ],
    );
    final val = MeetingDto(
      awayScore: $checkedConvert('awayScore', (v) => v as num),
      awayTeamName: $checkedConvert('awayTeamName', (v) => v as String),
      competitionName: $checkedConvert('competitionName', (v) => v as String?),
      homeScore: $checkedConvert('homeScore', (v) => v as num),
      homeTeamName: $checkedConvert('homeTeamName', (v) => v as String),
      kickoffAt: $checkedConvert('kickoffAt', (v) => v as String),
      winner: $checkedConvert(
        'winner',
        (v) => $enumDecodeNullable(
          _$MeetingDtoWinnerEnumEnumMap,
          v,
          unknownValue: MeetingDtoWinnerEnum.unknownDefaultOpenApi,
        ),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$MeetingDtoToJson(MeetingDto instance) =>
    <String, dynamic>{
      'awayScore': instance.awayScore,
      'awayTeamName': instance.awayTeamName,
      'competitionName': instance.competitionName,
      'homeScore': instance.homeScore,
      'homeTeamName': instance.homeTeamName,
      'kickoffAt': instance.kickoffAt,
      'winner': _$MeetingDtoWinnerEnumEnumMap[instance.winner],
    };

const _$MeetingDtoWinnerEnumEnumMap = {
  MeetingDtoWinnerEnum.HOME: 'HOME',
  MeetingDtoWinnerEnum.AWAY: 'AWAY',
  MeetingDtoWinnerEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
