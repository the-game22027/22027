// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoginDtoCWProxy {
  LoginDto device(DeviceDto? device);

  LoginDto knownDeviceToken(String? knownDeviceToken);

  LoginDto password(String password);

  LoginDto username(String username);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoginDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoginDto(...).copyWith(id: 12, name: "My name")
  /// ````
  LoginDto call({
    DeviceDto? device,
    String? knownDeviceToken,
    String password,
    String username,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLoginDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLoginDto.copyWith.fieldName(...)`
class _$LoginDtoCWProxyImpl implements _$LoginDtoCWProxy {
  const _$LoginDtoCWProxyImpl(this._value);

  final LoginDto _value;

  @override
  LoginDto device(DeviceDto? device) => this(device: device);

  @override
  LoginDto knownDeviceToken(String? knownDeviceToken) =>
      this(knownDeviceToken: knownDeviceToken);

  @override
  LoginDto password(String password) => this(password: password);

  @override
  LoginDto username(String username) => this(username: username);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoginDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoginDto(...).copyWith(id: 12, name: "My name")
  /// ````
  LoginDto call({
    Object? device = const $CopyWithPlaceholder(),
    Object? knownDeviceToken = const $CopyWithPlaceholder(),
    Object? password = const $CopyWithPlaceholder(),
    Object? username = const $CopyWithPlaceholder(),
  }) {
    return LoginDto(
      device: device == const $CopyWithPlaceholder()
          ? _value.device
          // ignore: cast_nullable_to_non_nullable
          : device as DeviceDto?,
      knownDeviceToken: knownDeviceToken == const $CopyWithPlaceholder()
          ? _value.knownDeviceToken
          // ignore: cast_nullable_to_non_nullable
          : knownDeviceToken as String?,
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

extension $LoginDtoCopyWith on LoginDto {
  /// Returns a callable class that can be used as follows: `instanceOfLoginDto.copyWith(...)` or like so:`instanceOfLoginDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoginDtoCWProxy get copyWith => _$LoginDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginDto _$LoginDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LoginDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['password', 'username']);
      final val = LoginDto(
        device: $checkedConvert(
          'device',
          (v) =>
              v == null ? null : DeviceDto.fromJson(v as Map<String, dynamic>),
        ),
        knownDeviceToken: $checkedConvert(
          'knownDeviceToken',
          (v) => v as String?,
        ),
        password: $checkedConvert('password', (v) => v as String),
        username: $checkedConvert('username', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$LoginDtoToJson(LoginDto instance) => <String, dynamic>{
  'device': ?instance.device?.toJson(),
  'knownDeviceToken': ?instance.knownDeviceToken,
  'password': instance.password,
  'username': instance.username,
};
