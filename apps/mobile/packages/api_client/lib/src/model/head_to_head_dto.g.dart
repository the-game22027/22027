// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'head_to_head_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HeadToHeadDtoCWProxy {
  HeadToHeadDto awayWins(num awayWins);

  HeadToHeadDto draws(num draws);

  HeadToHeadDto homeWins(num homeWins);

  HeadToHeadDto meetings(List<MeetingDto> meetings);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `HeadToHeadDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// HeadToHeadDto(...).copyWith(id: 12, name: "My name")
  /// ````
  HeadToHeadDto call({
    num awayWins,
    num draws,
    num homeWins,
    List<MeetingDto> meetings,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfHeadToHeadDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfHeadToHeadDto.copyWith.fieldName(...)`
class _$HeadToHeadDtoCWProxyImpl implements _$HeadToHeadDtoCWProxy {
  const _$HeadToHeadDtoCWProxyImpl(this._value);

  final HeadToHeadDto _value;

  @override
  HeadToHeadDto awayWins(num awayWins) => this(awayWins: awayWins);

  @override
  HeadToHeadDto draws(num draws) => this(draws: draws);

  @override
  HeadToHeadDto homeWins(num homeWins) => this(homeWins: homeWins);

  @override
  HeadToHeadDto meetings(List<MeetingDto> meetings) => this(meetings: meetings);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `HeadToHeadDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// HeadToHeadDto(...).copyWith(id: 12, name: "My name")
  /// ````
  HeadToHeadDto call({
    Object? awayWins = const $CopyWithPlaceholder(),
    Object? draws = const $CopyWithPlaceholder(),
    Object? homeWins = const $CopyWithPlaceholder(),
    Object? meetings = const $CopyWithPlaceholder(),
  }) {
    return HeadToHeadDto(
      awayWins: awayWins == const $CopyWithPlaceholder()
          ? _value.awayWins
          // ignore: cast_nullable_to_non_nullable
          : awayWins as num,
      draws: draws == const $CopyWithPlaceholder()
          ? _value.draws
          // ignore: cast_nullable_to_non_nullable
          : draws as num,
      homeWins: homeWins == const $CopyWithPlaceholder()
          ? _value.homeWins
          // ignore: cast_nullable_to_non_nullable
          : homeWins as num,
      meetings: meetings == const $CopyWithPlaceholder()
          ? _value.meetings
          // ignore: cast_nullable_to_non_nullable
          : meetings as List<MeetingDto>,
    );
  }
}

extension $HeadToHeadDtoCopyWith on HeadToHeadDto {
  /// Returns a callable class that can be used as follows: `instanceOfHeadToHeadDto.copyWith(...)` or like so:`instanceOfHeadToHeadDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HeadToHeadDtoCWProxy get copyWith => _$HeadToHeadDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HeadToHeadDto _$HeadToHeadDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HeadToHeadDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['awayWins', 'draws', 'homeWins', 'meetings'],
      );
      final val = HeadToHeadDto(
        awayWins: $checkedConvert('awayWins', (v) => v as num),
        draws: $checkedConvert('draws', (v) => v as num),
        homeWins: $checkedConvert('homeWins', (v) => v as num),
        meetings: $checkedConvert(
          'meetings',
          (v) => (v as List<dynamic>)
              .map((e) => MeetingDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$HeadToHeadDtoToJson(HeadToHeadDto instance) =>
    <String, dynamic>{
      'awayWins': instance.awayWins,
      'draws': instance.draws,
      'homeWins': instance.homeWins,
      'meetings': instance.meetings.map((e) => e.toJson()).toList(),
    };
