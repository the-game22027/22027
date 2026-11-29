//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'invite_result_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InviteResultDto {
  /// Returns a new [InviteResultDto] instance.
  InviteResultDto({required this.result, required this.userId});

  /// NOT_AVAILABLE covers not a friend, a block either way and a deleted account, so blocks stay invisible.
  @JsonKey(
    name: r'result',
    required: true,
    includeIfNull: false,
    unknownEnumValue: InviteResultDtoResultEnum.unknownDefaultOpenApi,
  )
  final InviteResultDtoResultEnum result;

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InviteResultDto &&
          other.result == result &&
          other.userId == userId;

  @override
  int get hashCode => result.hashCode + userId.hashCode;

  factory InviteResultDto.fromJson(Map<String, dynamic> json) =>
      _$InviteResultDtoFromJson(json);

  Map<String, dynamic> toJson() => _$InviteResultDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// NOT_AVAILABLE covers not a friend, a block either way and a deleted account, so blocks stay invisible.
enum InviteResultDtoResultEnum {
  @JsonValue(r'INVITED')
  INVITED(r'INVITED'),
  @JsonValue(r'ALREADY_INVITED')
  ALREADY_INVITED(r'ALREADY_INVITED'),
  @JsonValue(r'ALREADY_MEMBER')
  ALREADY_MEMBER(r'ALREADY_MEMBER'),
  @JsonValue(r'NOT_AVAILABLE')
  NOT_AVAILABLE(r'NOT_AVAILABLE'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const InviteResultDtoResultEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
