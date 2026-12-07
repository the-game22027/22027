//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'report_avatar_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReportAvatarDto {
  /// Returns a new [ReportAvatarDto] instance.
  ReportAvatarDto({this.note, required this.reason});

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @JsonKey(
    name: r'reason',
    required: true,
    includeIfNull: false,
    unknownEnumValue: ReportAvatarDtoReasonEnum.unknownDefaultOpenApi,
  )
  final ReportAvatarDtoReasonEnum reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportAvatarDto && other.note == note && other.reason == reason;

  @override
  int get hashCode => note.hashCode + reason.hashCode;

  factory ReportAvatarDto.fromJson(Map<String, dynamic> json) =>
      _$ReportAvatarDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ReportAvatarDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ReportAvatarDtoReasonEnum {
  @JsonValue(r'INAPPROPRIATE')
  INAPPROPRIATE(r'INAPPROPRIATE'),
  @JsonValue(r'OFFENSIVE')
  OFFENSIVE(r'OFFENSIVE'),
  @JsonValue(r'IMPERSONATION')
  IMPERSONATION(r'IMPERSONATION'),
  @JsonValue(r'OTHER')
  OTHER(r'OTHER'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ReportAvatarDtoReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
