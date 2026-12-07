//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'avatar_report_created_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AvatarReportCreatedDto {
  /// Returns a new [AvatarReportCreatedDto] instance.
  AvatarReportCreatedDto({required this.reportId});

  @JsonKey(name: r'reportId', required: true, includeIfNull: false)
  final String reportId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AvatarReportCreatedDto && other.reportId == reportId;

  @override
  int get hashCode => reportId.hashCode;

  factory AvatarReportCreatedDto.fromJson(Map<String, dynamic> json) =>
      _$AvatarReportCreatedDtoFromJson(json);

  Map<String, dynamic> toJson() => _$AvatarReportCreatedDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
