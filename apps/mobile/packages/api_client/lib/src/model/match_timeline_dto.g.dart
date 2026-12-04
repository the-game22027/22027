// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_timeline_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MatchTimelineDtoCWProxy {
  MatchTimelineDto items(List<MatchEventDto> items);

  MatchTimelineDto stats(List<TeamStatDto> stats);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MatchTimelineDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MatchTimelineDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MatchTimelineDto call({List<MatchEventDto> items, List<TeamStatDto> stats});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMatchTimelineDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMatchTimelineDto.copyWith.fieldName(...)`
class _$MatchTimelineDtoCWProxyImpl implements _$MatchTimelineDtoCWProxy {
  const _$MatchTimelineDtoCWProxyImpl(this._value);

  final MatchTimelineDto _value;

  @override
  MatchTimelineDto items(List<MatchEventDto> items) => this(items: items);

  @override
  MatchTimelineDto stats(List<TeamStatDto> stats) => this(stats: stats);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MatchTimelineDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MatchTimelineDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MatchTimelineDto call({
    Object? items = const $CopyWithPlaceholder(),
    Object? stats = const $CopyWithPlaceholder(),
  }) {
    return MatchTimelineDto(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<MatchEventDto>,
      stats: stats == const $CopyWithPlaceholder()
          ? _value.stats
          // ignore: cast_nullable_to_non_nullable
          : stats as List<TeamStatDto>,
    );
  }
}

extension $MatchTimelineDtoCopyWith on MatchTimelineDto {
  /// Returns a callable class that can be used as follows: `instanceOfMatchTimelineDto.copyWith(...)` or like so:`instanceOfMatchTimelineDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MatchTimelineDtoCWProxy get copyWith => _$MatchTimelineDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MatchTimelineDto _$MatchTimelineDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MatchTimelineDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'stats']);
      final val = MatchTimelineDto(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => MatchEventDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        stats: $checkedConvert(
          'stats',
          (v) => (v as List<dynamic>)
              .map((e) => TeamStatDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MatchTimelineDtoToJson(MatchTimelineDto instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'stats': instance.stats.map((e) => e.toJson()).toList(),
    };
