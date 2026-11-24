// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battle_topic_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BattleTopicDtoCWProxy {
  BattleTopicDto counts(BattleTopicCountsDto counts);

  BattleTopicDto name(String name);

  BattleTopicDto slug(String slug);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleTopicDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleTopicDto(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleTopicDto call({BattleTopicCountsDto counts, String name, String slug});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBattleTopicDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBattleTopicDto.copyWith.fieldName(...)`
class _$BattleTopicDtoCWProxyImpl implements _$BattleTopicDtoCWProxy {
  const _$BattleTopicDtoCWProxyImpl(this._value);

  final BattleTopicDto _value;

  @override
  BattleTopicDto counts(BattleTopicCountsDto counts) => this(counts: counts);

  @override
  BattleTopicDto name(String name) => this(name: name);

  @override
  BattleTopicDto slug(String slug) => this(slug: slug);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleTopicDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleTopicDto(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleTopicDto call({
    Object? counts = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? slug = const $CopyWithPlaceholder(),
  }) {
    return BattleTopicDto(
      counts: counts == const $CopyWithPlaceholder()
          ? _value.counts
          // ignore: cast_nullable_to_non_nullable
          : counts as BattleTopicCountsDto,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      slug: slug == const $CopyWithPlaceholder()
          ? _value.slug
          // ignore: cast_nullable_to_non_nullable
          : slug as String,
    );
  }
}

extension $BattleTopicDtoCopyWith on BattleTopicDto {
  /// Returns a callable class that can be used as follows: `instanceOfBattleTopicDto.copyWith(...)` or like so:`instanceOfBattleTopicDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BattleTopicDtoCWProxy get copyWith => _$BattleTopicDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BattleTopicDto _$BattleTopicDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BattleTopicDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['counts', 'name', 'slug']);
      final val = BattleTopicDto(
        counts: $checkedConvert(
          'counts',
          (v) => BattleTopicCountsDto.fromJson(v as Map<String, dynamic>),
        ),
        name: $checkedConvert('name', (v) => v as String),
        slug: $checkedConvert('slug', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$BattleTopicDtoToJson(BattleTopicDto instance) =>
    <String, dynamic>{
      'counts': instance.counts.toJson(),
      'name': instance.name,
      'slug': instance.slug,
    };
