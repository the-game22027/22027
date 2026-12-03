//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/head_to_head_dto.dart';
import 'package:api_client/src/model/match_form_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'match_preview_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MatchPreviewDto {
  /// Returns a new [MatchPreviewDto] instance.
  MatchPreviewDto({required this.form, required this.headToHead});

  @JsonKey(name: r'form', required: true, includeIfNull: false)
  final MatchFormDto form;

  /// Null until the provider was asked; football-data.org and API-Football have it, the mock too.
  @JsonKey(name: r'headToHead', required: true, includeIfNull: true)
  final HeadToHeadDto? headToHead;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchPreviewDto &&
          other.form == form &&
          other.headToHead == headToHead;

  @override
  int get hashCode =>
      form.hashCode + (headToHead == null ? 0 : headToHead.hashCode);

  factory MatchPreviewDto.fromJson(Map<String, dynamic> json) =>
      _$MatchPreviewDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MatchPreviewDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
