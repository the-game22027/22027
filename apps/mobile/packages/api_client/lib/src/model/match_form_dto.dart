//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/team_form_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'match_form_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MatchFormDto {
  /// Returns a new [MatchFormDto] instance.
  MatchFormDto({required this.away, required this.home});

  @JsonKey(name: r'away', required: true, includeIfNull: false)
  final TeamFormDto away;

  @JsonKey(name: r'home', required: true, includeIfNull: false)
  final TeamFormDto home;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchFormDto && other.away == away && other.home == home;

  @override
  int get hashCode => away.hashCode + home.hashCode;

  factory MatchFormDto.fromJson(Map<String, dynamic> json) =>
      _$MatchFormDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MatchFormDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
