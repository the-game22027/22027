// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_avatar_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReportAvatarDtoCWProxy {
  ReportAvatarDto note(String? note);

  ReportAvatarDto reason(ReportAvatarDtoReasonEnum reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ReportAvatarDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ReportAvatarDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ReportAvatarDto call({String? note, ReportAvatarDtoReasonEnum reason});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfReportAvatarDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfReportAvatarDto.copyWith.fieldName(...)`
class _$ReportAvatarDtoCWProxyImpl implements _$ReportAvatarDtoCWProxy {
  const _$ReportAvatarDtoCWProxyImpl(this._value);

  final ReportAvatarDto _value;

  @override
  ReportAvatarDto note(String? note) => this(note: note);

  @override
  ReportAvatarDto reason(ReportAvatarDtoReasonEnum reason) =>
      this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ReportAvatarDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ReportAvatarDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ReportAvatarDto call({
    Object? note = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return ReportAvatarDto(
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as ReportAvatarDtoReasonEnum,
    );
  }
}

extension $ReportAvatarDtoCopyWith on ReportAvatarDto {
  /// Returns a callable class that can be used as follows: `instanceOfReportAvatarDto.copyWith(...)` or like so:`instanceOfReportAvatarDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReportAvatarDtoCWProxy get copyWith => _$ReportAvatarDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportAvatarDto _$ReportAvatarDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReportAvatarDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['reason']);
      final val = ReportAvatarDto(
        note: $checkedConvert('note', (v) => v as String?),
        reason: $checkedConvert(
          'reason',
          (v) => $enumDecode(
            _$ReportAvatarDtoReasonEnumEnumMap,
            v,
            unknownValue: ReportAvatarDtoReasonEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ReportAvatarDtoToJson(ReportAvatarDto instance) =>
    <String, dynamic>{
      'note': ?instance.note,
      'reason': _$ReportAvatarDtoReasonEnumEnumMap[instance.reason]!,
    };

const _$ReportAvatarDtoReasonEnumEnumMap = {
  ReportAvatarDtoReasonEnum.INAPPROPRIATE: 'INAPPROPRIATE',
  ReportAvatarDtoReasonEnum.OFFENSIVE: 'OFFENSIVE',
  ReportAvatarDtoReasonEnum.IMPERSONATION: 'IMPERSONATION',
  ReportAvatarDtoReasonEnum.OTHER: 'OTHER',
  ReportAvatarDtoReasonEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
