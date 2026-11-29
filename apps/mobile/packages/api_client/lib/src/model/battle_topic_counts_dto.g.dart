// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battle_topic_counts_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BattleTopicCountsDtoCWProxy {
  BattleTopicCountsDto EASY(num EASY);

  BattleTopicCountsDto HARD(num HARD);

  BattleTopicCountsDto MEDIUM(num MEDIUM);

  BattleTopicCountsDto MIXED(num MIXED);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleTopicCountsDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleTopicCountsDto(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleTopicCountsDto call({num EASY, num HARD, num MEDIUM, num MIXED});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBattleTopicCountsDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBattleTopicCountsDto.copyWith.fieldName(...)`
class _$BattleTopicCountsDtoCWProxyImpl
    implements _$BattleTopicCountsDtoCWProxy {
  const _$BattleTopicCountsDtoCWProxyImpl(this._value);

  final BattleTopicCountsDto _value;

  @override
  BattleTopicCountsDto EASY(num EASY) => this(EASY: EASY);

  @override
  BattleTopicCountsDto HARD(num HARD) => this(HARD: HARD);

  @override
  BattleTopicCountsDto MEDIUM(num MEDIUM) => this(MEDIUM: MEDIUM);

  @override
  BattleTopicCountsDto MIXED(num MIXED) => this(MIXED: MIXED);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleTopicCountsDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleTopicCountsDto(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleTopicCountsDto call({
    Object? EASY = const $CopyWithPlaceholder(),
    Object? HARD = const $CopyWithPlaceholder(),
    Object? MEDIUM = const $CopyWithPlaceholder(),
    Object? MIXED = const $CopyWithPlaceholder(),
  }) {
    return BattleTopicCountsDto(
      EASY: EASY == const $CopyWithPlaceholder()
          ? _value.EASY
          // ignore: cast_nullable_to_non_nullable
          : EASY as num,
      HARD: HARD == const $CopyWithPlaceholder()
          ? _value.HARD
          // ignore: cast_nullable_to_non_nullable
          : HARD as num,
      MEDIUM: MEDIUM == const $CopyWithPlaceholder()
          ? _value.MEDIUM
          // ignore: cast_nullable_to_non_nullable
          : MEDIUM as num,
      MIXED: MIXED == const $CopyWithPlaceholder()
          ? _value.MIXED
          // ignore: cast_nullable_to_non_nullable
          : MIXED as num,
    );
  }
}

extension $BattleTopicCountsDtoCopyWith on BattleTopicCountsDto {
  /// Returns a callable class that can be used as follows: `instanceOfBattleTopicCountsDto.copyWith(...)` or like so:`instanceOfBattleTopicCountsDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BattleTopicCountsDtoCWProxy get copyWith =>
      _$BattleTopicCountsDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BattleTopicCountsDto _$BattleTopicCountsDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BattleTopicCountsDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['EASY', 'HARD', 'MEDIUM', 'MIXED']);
  final val = BattleTopicCountsDto(
    EASY: $checkedConvert('EASY', (v) => v as num),
    HARD: $checkedConvert('HARD', (v) => v as num),
    MEDIUM: $checkedConvert('MEDIUM', (v) => v as num),
    MIXED: $checkedConvert('MIXED', (v) => v as num),
  );
  return val;
});

Map<String, dynamic> _$BattleTopicCountsDtoToJson(
  BattleTopicCountsDto instance,
) => <String, dynamic>{
  'EASY': instance.EASY,
  'HARD': instance.HARD,
  'MEDIUM': instance.MEDIUM,
  'MIXED': instance.MIXED,
};
