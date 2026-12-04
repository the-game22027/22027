// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_preview_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MatchPreviewDtoCWProxy {
  MatchPreviewDto form(MatchFormDto form);

  MatchPreviewDto headToHead(HeadToHeadDto? headToHead);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MatchPreviewDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MatchPreviewDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MatchPreviewDto call({MatchFormDto form, HeadToHeadDto? headToHead});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMatchPreviewDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMatchPreviewDto.copyWith.fieldName(...)`
class _$MatchPreviewDtoCWProxyImpl implements _$MatchPreviewDtoCWProxy {
  const _$MatchPreviewDtoCWProxyImpl(this._value);

  final MatchPreviewDto _value;

  @override
  MatchPreviewDto form(MatchFormDto form) => this(form: form);

  @override
  MatchPreviewDto headToHead(HeadToHeadDto? headToHead) =>
      this(headToHead: headToHead);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MatchPreviewDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MatchPreviewDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MatchPreviewDto call({
    Object? form = const $CopyWithPlaceholder(),
    Object? headToHead = const $CopyWithPlaceholder(),
  }) {
    return MatchPreviewDto(
      form: form == const $CopyWithPlaceholder()
          ? _value.form
          // ignore: cast_nullable_to_non_nullable
          : form as MatchFormDto,
      headToHead: headToHead == const $CopyWithPlaceholder()
          ? _value.headToHead
          // ignore: cast_nullable_to_non_nullable
          : headToHead as HeadToHeadDto?,
    );
  }
}

extension $MatchPreviewDtoCopyWith on MatchPreviewDto {
  /// Returns a callable class that can be used as follows: `instanceOfMatchPreviewDto.copyWith(...)` or like so:`instanceOfMatchPreviewDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MatchPreviewDtoCWProxy get copyWith => _$MatchPreviewDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MatchPreviewDto _$MatchPreviewDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MatchPreviewDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['form', 'headToHead']);
      final val = MatchPreviewDto(
        form: $checkedConvert(
          'form',
          (v) => MatchFormDto.fromJson(v as Map<String, dynamic>),
        ),
        headToHead: $checkedConvert(
          'headToHead',
          (v) => v == null
              ? null
              : HeadToHeadDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MatchPreviewDtoToJson(MatchPreviewDto instance) =>
    <String, dynamic>{
      'form': instance.form.toJson(),
      'headToHead': instance.headToHead?.toJson(),
    };
