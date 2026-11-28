//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/device_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'login_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoginDto {
  /// Returns a new [LoginDto] instance.
  LoginDto({
    this.device,

    this.knownDeviceToken,

    required this.password,

    required this.username,
  });

  @JsonKey(name: r'device', required: false, includeIfNull: false)
  final DeviceDto? device;

  /// From an earlier password sign-in on this device: lets it past a lockout strangers caused (ADR-0031).
  @JsonKey(name: r'knownDeviceToken', required: false, includeIfNull: false)
  final String? knownDeviceToken;

  @JsonKey(name: r'password', required: true, includeIfNull: false)
  final String password;

  @JsonKey(name: r'username', required: true, includeIfNull: false)
  final String username;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoginDto &&
          other.device == device &&
          other.knownDeviceToken == knownDeviceToken &&
          other.password == password &&
          other.username == username;

  @override
  int get hashCode =>
      device.hashCode +
      knownDeviceToken.hashCode +
      password.hashCode +
      username.hashCode;

  factory LoginDto.fromJson(Map<String, dynamic> json) =>
      _$LoginDtoFromJson(json);

  Map<String, dynamic> toJson() => _$LoginDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
