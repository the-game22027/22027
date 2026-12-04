// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'man_of_the_match_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManOfTheMatchDtoCWProxy {
  ManOfTheMatchDto leaders(List<MotmPlayerDto> leaders);

  ManOfTheMatchDto status(ManOfTheMatchDtoStatusEnum status);

  ManOfTheMatchDto winners(List<MotmPlayerDto> winners);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ManOfTheMatchDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ManOfTheMatchDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ManOfTheMatchDto call({
    List<MotmPlayerDto> leaders,
    ManOfTheMatchDtoStatusEnum status,
    List<MotmPlayerDto> winners,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfManOfTheMatchDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfManOfTheMatchDto.copyWith.fieldName(...)`
class _$ManOfTheMatchDtoCWProxyImpl implements _$ManOfTheMatchDtoCWProxy {
  const _$ManOfTheMatchDtoCWProxyImpl(this._value);

  final ManOfTheMatchDto _value;

  @override
  ManOfTheMatchDto leaders(List<MotmPlayerDto> leaders) =>
      this(leaders: leaders);

  @override
  ManOfTheMatchDto status(ManOfTheMatchDtoStatusEnum status) =>
      this(status: status);

  @override
  ManOfTheMatchDto winners(List<MotmPlayerDto> winners) =>
      this(winners: winners);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ManOfTheMatchDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ManOfTheMatchDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ManOfTheMatchDto call({
    Object? leaders = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? winners = const $CopyWithPlaceholder(),
  }) {
    return ManOfTheMatchDto(
      leaders: leaders == const $CopyWithPlaceholder()
          ? _value.leaders
          // ignore: cast_nullable_to_non_nullable
          : leaders as List<MotmPlayerDto>,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as ManOfTheMatchDtoStatusEnum,
      winners: winners == const $CopyWithPlaceholder()
          ? _value.winners
          // ignore: cast_nullable_to_non_nullable
          : winners as List<MotmPlayerDto>,
    );
  }
}

extension $ManOfTheMatchDtoCopyWith on ManOfTheMatchDto {
  /// Returns a callable class that can be used as follows: `instanceOfManOfTheMatchDto.copyWith(...)` or like so:`instanceOfManOfTheMatchDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManOfTheMatchDtoCWProxy get copyWith => _$ManOfTheMatchDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManOfTheMatchDto _$ManOfTheMatchDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManOfTheMatchDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['leaders', 'status', 'winners']);
      final val = ManOfTheMatchDto(
        leaders: $checkedConvert(
          'leaders',
          (v) => (v as List<dynamic>)
              .map((e) => MotmPlayerDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$ManOfTheMatchDtoStatusEnumEnumMap,
            v,
            unknownValue: ManOfTheMatchDtoStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        winners: $checkedConvert(
          'winners',
          (v) => (v as List<dynamic>)
              .map((e) => MotmPlayerDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManOfTheMatchDtoToJson(ManOfTheMatchDto instance) =>
    <String, dynamic>{
      'leaders': instance.leaders.map((e) => e.toJson()).toList(),
      'status': _$ManOfTheMatchDtoStatusEnumEnumMap[instance.status]!,
      'winners': instance.winners.map((e) => e.toJson()).toList(),
    };

const _$ManOfTheMatchDtoStatusEnumEnumMap = {
  ManOfTheMatchDtoStatusEnum.WAITING_FOR_LINEUPS: 'WAITING_FOR_LINEUPS',
  ManOfTheMatchDtoStatusEnum.OPEN: 'OPEN',
  ManOfTheMatchDtoStatusEnum.LOCKED: 'LOCKED',
  ManOfTheMatchDtoStatusEnum.DECIDED: 'DECIDED',
  ManOfTheMatchDtoStatusEnum.NO_RESULT: 'NO_RESULT',
  ManOfTheMatchDtoStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
