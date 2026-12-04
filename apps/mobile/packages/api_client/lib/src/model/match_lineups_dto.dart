//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/team_lineup_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'match_lineups_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MatchLineupsDto {
  /// Returns a new [MatchLineupsDto] instance.
  MatchLineupsDto({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<TeamLineupDto> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchLineupsDto && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory MatchLineupsDto.fromJson(Map<String, dynamic> json) =>
      _$MatchLineupsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MatchLineupsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
