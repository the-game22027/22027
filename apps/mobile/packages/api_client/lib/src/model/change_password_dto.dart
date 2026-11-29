//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/device_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'change_password_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChangePasswordDto {
  /// Returns a new [ChangePasswordDto] instance.
  ChangePasswordDto({
    required this.currentPassword,

    this.device,

    required this.newPassword,
  });

  @JsonKey(name: r'currentPassword', required: true, includeIfNull: false)
  final String currentPassword;

  @JsonKey(name: r'device', required: false, includeIfNull: false)
  final DeviceDto? device;

  @JsonKey(name: r'newPassword', required: true, includeIfNull: false)
  final String newPassword;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChangePasswordDto &&
          other.currentPassword == currentPassword &&
          other.device == device &&
          other.newPassword == newPassword;

  @override
  int get hashCode =>
      currentPassword.hashCode + device.hashCode + newPassword.hashCode;

  factory ChangePasswordDto.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ChangePasswordDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
