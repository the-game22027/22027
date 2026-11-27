//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/invite_result_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'invite_results_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InviteResultsDto {
  /// Returns a new [InviteResultsDto] instance.
  InviteResultsDto({required this.results});

  @JsonKey(name: r'results', required: true, includeIfNull: false)
  final List<InviteResultDto> results;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InviteResultsDto && other.results == results;

  @override
  int get hashCode => results.hashCode;

  factory InviteResultsDto.fromJson(Map<String, dynamic> json) =>
      _$InviteResultsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$InviteResultsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
