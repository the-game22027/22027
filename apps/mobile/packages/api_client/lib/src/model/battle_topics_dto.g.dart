// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battle_topics_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BattleTopicsDtoCWProxy {
  BattleTopicsDto items(List<BattleTopicDto> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleTopicsDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleTopicsDto(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleTopicsDto call({List<BattleTopicDto> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBattleTopicsDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBattleTopicsDto.copyWith.fieldName(...)`
class _$BattleTopicsDtoCWProxyImpl implements _$BattleTopicsDtoCWProxy {
  const _$BattleTopicsDtoCWProxyImpl(this._value);

  final BattleTopicsDto _value;

  @override
  BattleTopicsDto items(List<BattleTopicDto> items) => this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleTopicsDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleTopicsDto(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleTopicsDto call({Object? items = const $CopyWithPlaceholder()}) {
    return BattleTopicsDto(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<BattleTopicDto>,
    );
  }
}

extension $BattleTopicsDtoCopyWith on BattleTopicsDto {
  /// Returns a callable class that can be used as follows: `instanceOfBattleTopicsDto.copyWith(...)` or like so:`instanceOfBattleTopicsDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BattleTopicsDtoCWProxy get copyWith => _$BattleTopicsDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BattleTopicsDto _$BattleTopicsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BattleTopicsDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = BattleTopicsDto(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => BattleTopicDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BattleTopicsDtoToJson(BattleTopicsDto instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
