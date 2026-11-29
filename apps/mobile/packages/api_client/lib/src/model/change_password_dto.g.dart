// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_password_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChangePasswordDtoCWProxy {
  ChangePasswordDto currentPassword(String currentPassword);

  ChangePasswordDto device(DeviceDto? device);

  ChangePasswordDto newPassword(String newPassword);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChangePasswordDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChangePasswordDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ChangePasswordDto call({
    String currentPassword,
    DeviceDto? device,
    String newPassword,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChangePasswordDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChangePasswordDto.copyWith.fieldName(...)`
class _$ChangePasswordDtoCWProxyImpl implements _$ChangePasswordDtoCWProxy {
  const _$ChangePasswordDtoCWProxyImpl(this._value);

  final ChangePasswordDto _value;

  @override
  ChangePasswordDto currentPassword(String currentPassword) =>
      this(currentPassword: currentPassword);

  @override
  ChangePasswordDto device(DeviceDto? device) => this(device: device);

  @override
  ChangePasswordDto newPassword(String newPassword) =>
      this(newPassword: newPassword);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChangePasswordDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChangePasswordDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ChangePasswordDto call({
    Object? currentPassword = const $CopyWithPlaceholder(),
    Object? device = const $CopyWithPlaceholder(),
    Object? newPassword = const $CopyWithPlaceholder(),
  }) {
    return ChangePasswordDto(
      currentPassword: currentPassword == const $CopyWithPlaceholder()
          ? _value.currentPassword
          // ignore: cast_nullable_to_non_nullable
          : currentPassword as String,
      device: device == const $CopyWithPlaceholder()
          ? _value.device
          // ignore: cast_nullable_to_non_nullable
          : device as DeviceDto?,
      newPassword: newPassword == const $CopyWithPlaceholder()
          ? _value.newPassword
          // ignore: cast_nullable_to_non_nullable
          : newPassword as String,
    );
  }
}

extension $ChangePasswordDtoCopyWith on ChangePasswordDto {
  /// Returns a callable class that can be used as follows: `instanceOfChangePasswordDto.copyWith(...)` or like so:`instanceOfChangePasswordDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChangePasswordDtoCWProxy get copyWith =>
      _$ChangePasswordDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangePasswordDto _$ChangePasswordDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ChangePasswordDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['currentPassword', 'newPassword']);
      final val = ChangePasswordDto(
        currentPassword: $checkedConvert('currentPassword', (v) => v as String),
        device: $checkedConvert(
          'device',
          (v) =>
              v == null ? null : DeviceDto.fromJson(v as Map<String, dynamic>),
        ),
        newPassword: $checkedConvert('newPassword', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ChangePasswordDtoToJson(ChangePasswordDto instance) =>
    <String, dynamic>{
      'currentPassword': instance.currentPassword,
      'device': ?instance.device?.toJson(),
      'newPassword': instance.newPassword,
    };
