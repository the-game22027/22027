//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/team_stat_dto.dart';
import 'package:api_client/src/model/match_event_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'match_timeline_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MatchTimelineDto {
  /// Returns a new [MatchTimelineDto] instance.
  MatchTimelineDto({required this.items, required this.stats});

  /// Newest first.
  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<MatchEventDto> items;

  @JsonKey(name: r'stats', required: true, includeIfNull: false)
  final List<TeamStatDto> stats;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchTimelineDto && other.items == items && other.stats == stats;

  @override
  int get hashCode => items.hashCode + stats.hashCode;

  factory MatchTimelineDto.fromJson(Map<String, dynamic> json) =>
      _$MatchTimelineDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MatchTimelineDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
