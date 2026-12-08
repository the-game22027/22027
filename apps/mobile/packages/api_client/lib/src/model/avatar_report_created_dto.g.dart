// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar_report_created_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AvatarReportCreatedDtoCWProxy {
  AvatarReportCreatedDto reportId(String reportId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AvatarReportCreatedDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AvatarReportCreatedDto(...).copyWith(id: 12, name: "My name")
  /// ````
  AvatarReportCreatedDto call({String reportId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAvatarReportCreatedDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAvatarReportCreatedDto.copyWith.fieldName(...)`
class _$AvatarReportCreatedDtoCWProxyImpl
    implements _$AvatarReportCreatedDtoCWProxy {
  const _$AvatarReportCreatedDtoCWProxyImpl(this._value);

  final AvatarReportCreatedDto _value;

  @override
  AvatarReportCreatedDto reportId(String reportId) => this(reportId: reportId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AvatarReportCreatedDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AvatarReportCreatedDto(...).copyWith(id: 12, name: "My name")
  /// ````
  AvatarReportCreatedDto call({
    Object? reportId = const $CopyWithPlaceholder(),
  }) {
    return AvatarReportCreatedDto(
      reportId: reportId == const $CopyWithPlaceholder()
          ? _value.reportId
          // ignore: cast_nullable_to_non_nullable
          : reportId as String,
    );
  }
}

extension $AvatarReportCreatedDtoCopyWith on AvatarReportCreatedDto {
  /// Returns a callable class that can be used as follows: `instanceOfAvatarReportCreatedDto.copyWith(...)` or like so:`instanceOfAvatarReportCreatedDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AvatarReportCreatedDtoCWProxy get copyWith =>
      _$AvatarReportCreatedDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AvatarReportCreatedDto _$AvatarReportCreatedDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AvatarReportCreatedDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['reportId']);
  final val = AvatarReportCreatedDto(
    reportId: $checkedConvert('reportId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AvatarReportCreatedDtoToJson(
  AvatarReportCreatedDto instance,
) => <String, dynamic>{'reportId': instance.reportId};
