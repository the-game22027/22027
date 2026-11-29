// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RegisterDtoCWProxy {
  RegisterDto device(DeviceDto? device);

  RegisterDto password(String password);

  RegisterDto username(String username);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegisterDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegisterDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RegisterDto call({DeviceDto? device, String password, String username});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRegisterDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRegisterDto.copyWith.fieldName(...)`
class _$RegisterDtoCWProxyImpl implements _$RegisterDtoCWProxy {
  const _$RegisterDtoCWProxyImpl(this._value);

  final RegisterDto _value;

  @override
  RegisterDto device(DeviceDto? device) => this(device: device);

  @override
  RegisterDto password(String password) => this(password: password);

  @override
  RegisterDto username(String username) => this(username: username);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegisterDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegisterDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RegisterDto call({
    Object? device = const $CopyWithPlaceholder(),
    Object? password = const $CopyWithPlaceholder(),
    Object? username = const $CopyWithPlaceholder(),
  }) {
    return RegisterDto(
      device: device == const $CopyWithPlaceholder()
          ? _value.device
          // ignore: cast_nullable_to_non_nullable
          : device as DeviceDto?,
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String,
      username: username == const $CopyWithPlaceholder()
          ? _value.username
          // ignore: cast_nullable_to_non_nullable
          : username as String,
    );
  }
}

extension $RegisterDtoCopyWith on RegisterDto {
  /// Returns a callable class that can be used as follows: `instanceOfRegisterDto.copyWith(...)` or like so:`instanceOfRegisterDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RegisterDtoCWProxy get copyWith => _$RegisterDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterDto _$RegisterDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RegisterDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['password', 'username']);
      final val = RegisterDto(
        device: $checkedConvert(
          'device',
          (v) =>
              v == null ? null : DeviceDto.fromJson(v as Map<String, dynamic>),
        ),
        password: $checkedConvert('password', (v) => v as String),
        username: $checkedConvert('username', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$RegisterDtoToJson(RegisterDto instance) =>
    <String, dynamic>{
      'device': ?instance.device?.toJson(),
      'password': instance.password,
      'username': instance.username,
    };
